# RV64IMAC (C = Zca) + Zicsr + Zifencei + Zicntr + S + U + H + Sstc, Svade, Zicclsm, PMP;
# paging up to the mode set below.
# Applied to sail-riscv config/rv64d_v256_e64.json (comments stripped).

# Paging: the largest satp mode, "Sv39", "Sv48" or "Sv57". Every smaller mode is supported too
# (Sv48 requires Sv39, Sv57 requires Sv48), vsatp takes the same modes and hgatp their x4 forms.
def paging: "Sv39";

def off: .supported = false;
def on: .supported = true;
(["Sv39","Sv48","Sv57"] | index([paging])) as $top
| if $top == null then error("paging must be Sv39, Sv48 or Sv57") else . end
| (["Sv39","Sv48","Sv57"][0:$top + 1]) as $modes
| def chosen($k): any($modes[]; . == $k);
.extensions |= (
  reduce ("F","D","B","Zibi","Zic64b","Zicbom","Zicbop","Zicboz","Zicfilp","Zicfiss","Zicond",
          "Zihintntl","Zihintpause","Zihpm","Zilx","Zimop","Zmmul","Zabha","Zacas","Zawrs","Zfa","Zfbfmin",
          "Zfh","Zfhmin","Zfinx","Zdinx","Zcf","Zcd","Zcb","Zcmop","Zba","Zbb","Zbs","Zbc","Zbkb","Zbkc",
          "Zbkx","Zknd","Zkne","Zknh","Zkr","Zksed","Zksh","Zkt","Zhinx","Zhinxmin","Zvabd","Zvfbfmin",
          "Zvfbfwma","Zvfh","Zvfhmin","Zvbb","Zvbc","Zvkb","Zvkg","Zvkned","Zvknha","Zvknhb","Zvksed","Zvksh",
          "Zvkt","Ssccptr","Sdtrig","Ssccfg","Sscofpmf","Sha","Svadu","Svinval","Svrsw60t59b","Svnapot",
          "Svukte","Ssnpm","Smnpm","Smmpm","Smcdeleg","Smcntrpmf","Smdbltrp","Ssdbltrp","Sv32",
          "Ssqosid","Svpbmt","Svvptc","Sscsrind","Smcsrind") as $e (.; if has($e) then .[$e] |= off else . end)
  | reduce ("Zca","Sstc") as $e (.; .[$e] |= on)
  | reduce ("Sv39","Sv48","Sv57") as $m (.; .[$m].supported = chosen($m))
  | .V.support_level = "Disabled"
  | .H.geilen = 0
  | .H.hgatp_modes |= with_entries(.value = chosen(.key | rtrimstr("x4")))
  | .H.vsatp_modes |= with_entries(.value = chosen(.key))
)
