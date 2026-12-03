# Render only identified event sums and separately time-weighted percent values.
function field(key, i,a) {
  for(i=1;i<=NF;i++) { split($i,a,"="); if(a[1]==key)return a[2] }
  return "unknown"
}
/^samplingPeriod=/ { period=field("samplingPeriod") }
/^child=/ { wall=field("wall_seconds") }
/^metric=GpuTime / { duration=field("sum"); samples=field("count"); unit=field("unit") }
/^metric=L3_(HIT|MISS)_L3BANK[0-7] / {
  rows=rows "<br/>" field("metric") ": " field("sum") " " field("unit") "; samples=" field("count")
  if(field("unit")=="events") { total+=field("sum"); banks++; event=field("metric"); sub(/_L3BANK[0-7]$/, "", event) }
}
/^weighted_metric=(L3_SUPERQ_FULL_L3BANK[0-7]|XVE_STALL_SENDWR_XECORE[0-7]_XVE0_THREAD0) / {
  rows=rows "<br/>" field("weighted_metric") ": " field("mean_percent") " percent (GpuTime-weighted API mean)"
}
END {
  if(duration=="" || samples=="" || rows=="")exit 1
  print "    oa_" group "[\"" group "; GPU-wide synchronized workload window"
  print "      <br/>Recorded GpuTime=" duration " " unit "; samples=" samples "; sampling period=" period " ns"
  print "      <br/>Window wall=" wall " seconds; source=Intel runtime Level Zero time-based OA"
  if(banks==8) print "      <br/>" event " total across banks 0-7=" sprintf("%.17g",total) " events"
  print "      " rows "\"]"
}
