# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge


@cocotb.test()
async def test_project(dut):
    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # Look at one whole screen: 800 x 525 dots
    syncs = 0
    lit = 0
    old = None
    for _ in range(800 * 525):
        await FallingEdge(dut.clk)
        out = int(dut.uo_out.value)
        hsync = out >> 7
        if old == 0 and hsync == 1:
            syncs += 1
        old = hsync
        if out & 0b01110111:
            lit += 1

    assert syncs == 525, f"screen should have 525 lines, got {syncs}"
    assert lit > 0, "nothing was drawn"
    dut._log.info(f"525 lines, {lit} colored dots")
