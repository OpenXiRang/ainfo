package Archinfo;

import RegIf::*;
import ArchinfoRegs::*;
import Jep106::*;

typedef struct {
  Bit#(0) none;
} ArchinfoCfg;

interface ArchinfoIfc#(numeric type aw, numeric type dw,
                       numeric type bank, numeric type maker, numeric type part,
                       numeric type rev, numeric type harts, numeric type ramBytes);
  interface RegIf#(aw, dw) regs;
endinterface

module mkArchinfo#(ArchinfoCfg cfg)(ArchinfoIfc#(aw, dw, bank, maker, part, rev, harts, ramBytes))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 8, aw), Add#(_b, 32, dw));

  ArchinfoRegsIfc#(aw, dw) r <- mkArchinfoRegs;

  Jep106 id = jep106(valueOf(bank), valueOf(maker));

  Bit#(16) part16  = fromInteger(valueOf(part));
  Bit#(8)  rev8    = fromInteger(valueOf(rev));
  Bit#(8)  harts8  = fromInteger(valueOf(harts));

  rule show;
    r.vendor_in(mvendorid(id));
    r.soc_in(socId(id, fromInteger(valueOf(part))));
    r.revision_in(fromInteger(valueOf(rev)));
    r.harts_in(fromInteger(valueOf(harts)));
    r.ram_in(fromInteger(valueOf(ramBytes)));
    r.arch_id_in(32'h0600_0014);
    r.cap_in({ part16, rev8, harts8 });
    r.version_in(32'h0001_0000);
  endrule

  interface regs = r.regs;
endmodule

endpackage
