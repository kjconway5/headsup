"""Unit tests for rtl/counter.sv. Copy this file as a template for new modules.

Conventions:
  - Drive inputs and check outputs on the FALLING edge, so values are settled
    and there are no races with the rising-edge flops.
  - cocotb test names don't start with "test_", so pytest doesn't try to
    collect them itself; only test_counter() below is a pytest test.
"""

import cocotb
import pytest
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge

from runner import run_test


async def start(dut):
    """Start a 100 MHz clock and hold reset for 2 cycles. Returns on a falling edge."""
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start(start_high=False))
    dut.rst_i.value = 1
    dut.en_i.value = 0
    await ClockCycles(dut.clk_i, 2)
    await FallingEdge(dut.clk_i)
    dut.rst_i.value = 0


@cocotb.test()
async def resets_to_zero(dut):
    await start(dut)
    assert int(dut.count_o.value) == 0


@cocotb.test()
async def counts_when_enabled(dut):
    await start(dut)
    dut.en_i.value = 1
    await ClockCycles(dut.clk_i, 5, rising=False)
    assert int(dut.count_o.value) == 5


@cocotb.test()
async def holds_when_disabled(dut):
    await start(dut)
    dut.en_i.value = 1
    await ClockCycles(dut.clk_i, 3, rising=False)
    dut.en_i.value = 0
    await ClockCycles(dut.clk_i, 5, rising=False)
    assert int(dut.count_o.value) == 3


@cocotb.test()
async def wraps_around(dut):
    width = len(dut.count_o)
    await start(dut)
    dut.en_i.value = 1
    await ClockCycles(dut.clk_i, 2**width, rising=False)
    assert int(dut.count_o.value) == 0


@pytest.mark.parametrize("width", [4, 8])
def test_counter(width):
    run_test(toplevel="counter", sources=["counter.sv"], parameters={"WIDTH": width})
