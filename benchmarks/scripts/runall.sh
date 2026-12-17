cd /d/FoxPlusTest
for r in 1 2 3; do
 for cfg in N:2048 X:2048 N:3900 X:3900 X:10240; do
  m=${cfg%%:*}; s=${cfg#*:}
  echo "== run $r $m $s $(date +%T)"
  tools/runvfp.exe bench/bench.prg 3600 1500 "\"$m\",$s,\"${s}${m}_r$r\"" | grep -v PID
 done
done
echo BENCHDONE $(date +%T)
