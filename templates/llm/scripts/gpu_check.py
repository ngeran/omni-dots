"""GPU smoke test for this project: can the venv actually use the GPU?

Six checks, one PASS/FAIL line each; the exit status is 1 if any of them
fails. Run it inside the devShell, which sets what the checks depend on:

    just gpu-check          # same as: uv run python scripts/gpu_check.py

  torch import    torch loads and is a CUDA build (its kernel list is printed)
  driver library  libcuda.so.1 loads            -> LD_LIBRARY_PATH
  device          name, total and free VRAM
  bf16 matmul     a large matrix multiply, checked against an fp32 reference
  triton jit      compile and launch a kernel   -> TRITON_LIBCUDA_PATH + cc on PATH
  torch.compile   inductor generates and runs a Triton kernel

A FAIL line ends with the exception; flake.nix explains which variable is
behind each check.
"""
import ctypes
import sys
import time

torch = None  # imported by check_torch_import(); every later check needs it


# ── one check, one line ────────────────────────────────────────────────────


def check(name, fn):
    """Print the PASS/FAIL line of one check and return whether it passed.

    fn() returns the detail printed after PASS. Whatever it raises becomes the
    reason printed after FAIL, so one broken check cannot abort the others.
    """
    try:
        print(f"PASS  {name:<15}{fn()}")
    except Exception as e:  # noqa: BLE001
        print(f"FAIL  {name:<15}{type(e).__name__}: {str(e)[:300]}")
        return False
    return True


def skip(name):
    """The line printed for a check that cannot run because torch is missing."""
    print(f"FAIL  {name:<15}not run: torch did not import")
    return False


# ── the checks ──────────────────────────────────────────────────────────────


def check_torch_import():
    """A CPU-only build would import fine and only fail later, confusingly."""
    global torch
    import torch

    if torch.version.cuda is None:
        raise RuntimeError("this torch is a CPU-only build")
    return f"torch {torch.__version__}, kernels: {' '.join(torch.cuda.get_arch_list())}"


def check_driver_library():
    """The driver that torch loads with dlopen(): LD_LIBRARY_PATH must reach it."""
    ctypes.CDLL("libcuda.so.1")
    return "libcuda.so.1 loads"


def check_device():
    """Name and memory. cuda.init() carries the real reason when CUDA is absent."""
    if not torch.cuda.is_available():
        torch.cuda.init()
        raise RuntimeError("torch.cuda.is_available() is False")
    free, total = torch.cuda.mem_get_info()
    gib = 2**30
    name = torch.cuda.get_device_properties(0).name
    return f"{name}, {total / gib:.2f} GiB total, {free / gib:.2f} GiB free"


def check_bf16_matmul():
    """The speed is only reported; what is checked is the result, against fp32.

    The corner (64x64) is compared with the same slice computed in fp32. The
    results are of size ~90 (a row of 8192 products of standard-normal numbers),
    with outliers up to a few hundred, and bf16 rounds those with an absolute
    error of up to 1.0. The tolerance, 2.0 plus 5 % of the fp32 value, is twice
    that.
    """
    n = 8192
    a = torch.randn(n, n, device="cuda", dtype=torch.bfloat16)
    b = torch.randn(n, n, device="cuda", dtype=torch.bfloat16)
    a @ b  # warm-up: loads cuBLAS and picks the kernel
    torch.cuda.synchronize()
    start = time.perf_counter()
    c = a @ b
    torch.cuda.synchronize()
    seconds = time.perf_counter() - start

    corner, reference = c[:64, :64].float(), a[:64].float() @ b[:, :64].float()
    max_diff = (corner - reference).abs().max().item()
    if not torch.allclose(corner, reference, rtol=0.05, atol=2.0):
        raise RuntimeError(f"differs from fp32 by up to {max_diff:.2f}")
    return (
        f"bf16 {n}x{n} in {seconds * 1e3:.0f} ms = {2 * n**3 / seconds / 1e12:.0f} TFLOPS, "
        f"corner matches fp32 within 2.0 + 5% (max diff {max_diff:.2f})"
    )


def check_triton_jit():
    """Triton builds every kernel at run time: it needs the driver and a C compiler."""
    import triton
    import triton.language as tl

    @triton.jit
    def vector_add(x, y, z, n, BLOCK: tl.constexpr):
        offsets = tl.program_id(0) * BLOCK + tl.arange(0, BLOCK)
        mask = offsets < n
        tl.store(
            z + offsets,
            tl.load(x + offsets, mask=mask) + tl.load(y + offsets, mask=mask),
            mask=mask,
        )

    n = 1 << 20
    x = torch.randn(n, device="cuda")
    y = torch.randn(n, device="cuda")
    z = torch.empty_like(x)
    vector_add[(triton.cdiv(n, 1024),)](x, y, z, n, BLOCK=1024)
    torch.cuda.synchronize()
    if not torch.allclose(z, x + y):
        raise RuntimeError("the kernel ran but the result is wrong")
    return f"vector add compiled and ran (triton {triton.__version__})"


def check_torch_compile():
    """Inductor writes and runs a Triton kernel: the path Unsloth depends on."""

    def gated_gelu(x):
        return torch.nn.functional.gelu(x) * (1 + torch.sigmoid(x))

    compiled = torch.compile(gated_gelu)
    compiled(torch.randn(4096, 4096, device="cuda", dtype=torch.bfloat16))
    torch.cuda.synchronize()
    return "inductor kernel generated and ran"


def main() -> None:
    results = [check("torch import", check_torch_import)]
    rest = (
        ("driver library", check_driver_library),
        ("device", check_device),
        ("bf16 matmul", check_bf16_matmul),
        ("triton jit", check_triton_jit),
        ("torch.compile", check_torch_compile),
    )
    for name, fn in rest:
        results.append(check(name, fn) if results[0] else skip(name))
    sys.exit(0 if all(results) else 1)


if __name__ == "__main__":
    main()
