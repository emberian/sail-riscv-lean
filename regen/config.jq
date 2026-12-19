# RV64IMA + Zicsr + Zifencei + Zicntr + S + U + H, Sv39 (+ Sv39x4), Svade, Zicclsm, PMP.
# Applied to sail-riscv config/rv64d_v256_e64.json (comments stripped).
def off: .supported = false;
.extensions |= (
  reduce ("F","D","B","Zibi","Zic64b","Zicbom","Zicbop","Zicboz","Zicfilp","Zicfiss","Zicond",
          "Zihintntl","Zihintpause","Zihpm","Zilx","Zimop","Zmmul","Zabha","Zacas","Zawrs","Zfa","Zfbfmin",
          "Zfh","Zfhmin","Zfinx","Zdinx","Zca","Zcf","Zcd","Zcb","Zcmop","Zba","Zbb","Zbs","Zbc","Zbkb","Zbkc",
          "Zbkx","Zknd","Zkne","Zknh","Zkr","Zksed","Zksh","Zkt","Zhinx","Zhinxmin","Zvabd","Zvfbfmin",
          "Zvfbfwma","Zvfh","Zvfhmin","Zvbb","Zvbc","Zvkb","Zvkg","Zvkned","Zvknha","Zvknhb","Zvksed","Zvksh",
          "Zvkt","Ssccptr","Sdtrig","Ssccfg","Sscofpmf","Sha","Sstc","Svadu","Svinval","Svrsw60t59b","Svnapot",
          "Svukte","Ssnpm","Smnpm","Smmpm","Smcdeleg","Smcntrpmf","Smdbltrp","Ssdbltrp","Sv32","Sv48","Sv57",
          "Ssqosid","Svpbmt","Svvptc","Sscsrind","Smcsrind") as $e (.; if has($e) then .[$e] |= off else . end)
  | .V.support_level = "Disabled"
  | .H.geilen = 0
  | .H.hgatp_modes = (.H.hgatp_modes | with_entries(.value = (.key == "Sv39x4")))
  | .H.vsatp_modes = (.H.vsatp_modes | with_entries(.value = (.key == "Sv39")))
)
