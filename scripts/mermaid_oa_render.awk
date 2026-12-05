# Accept only complete, named schemas verified on this runtime. Extra unrelated
# runtime metrics are ignored; a different group cannot supply a missing metric.
function field(key, i,a) {
  for(i=1;i<=NF;i++) { split($i,a,"="); if(a[1]==key)return a[2] }
  return ""
}
function numeric(value) { return value ~ /^[+]?[0-9]+([.][0-9]*)?([eE][+-]?[0-9]+)?$/ }
function integer(value) { return value ~ /^[0-9]+$/ }
BEGIN {
  if(group=="Ext6" || group=="Ext236") {
    kind="events"; event=group=="Ext6"?"L3_HIT":"L3_MISS"
    for(i=0;i<8;i++) { names[++required]=event "_L3BANK" i; expected[names[required]]=1 }
  } else if(group=="Ext13" || group=="Ext14") {
    kind="percent"; first=group=="Ext13"?0:4
    for(i=first;i<first+4;i++) { names[++required]="L3_SUPERQ_FULL_L3BANK" i; expected[names[required]]=1 }
  } else if(group=="Ext173") {
    kind="percent"; names[++required]="XVE_STALL_SENDWR_XECORE0_XVE0_THREAD0"; expected[names[required]]=1
  } else if(group=="ComputeOverview") {
    # Whole-window byte totals. Its XVE percentages read zero on Arc 140T and are not reported.
    kind="bytes"
    split("L3_BYTE_READ L3_BYTE_WRITE GPU_MEMORY_BYTE_READ GPU_MEMORY_BYTE_WRITE", list, " ")
    for(i=1;i<=4;i++) { names[++required]=list[i]; expected[list[i]]=1 }
  } else bad=1
}
/^candidate=/ { if(candidate++ || field("candidate")!=group)bad=1 }
/^samplingPeriod=/ { if(period!="")bad=1; period=field("samplingPeriod") }
/^child=/ {
  if(child++ || field("child")!="0" || field("dropped")!="0")bad=1
  wall=field("wall_seconds")
}
/^metric=GpuTime / {
  if(gpu++)bad=1
  duration=field("sum"); samples=field("count"); unit=field("unit")
}
/^metric=/ {
  name=field("metric")
  if(name in expected) {
    if(raw[name]++ || field("unit")!=kind || !numeric(field("sum")))bad=1
    count[name]=field("count"); value[name]=field("sum")
  }
}
/^weighted_metric=/ {
  name=field("weighted_metric")
  if(name in expected) {
    if(weighted[name]++ || !numeric(field("mean_percent")) || field("mean_percent")+0>100)bad=1
    mean[name]=field("mean_percent"); weighted_duration[name]=field("duration_ns")
  }
}
END {
  if(bad || candidate!=1 || child!=1 || gpu!=1 || unit!="ns" || !numeric(duration) ||
      !integer(samples) || samples+0<1 || !integer(period) || period+0<1 || !numeric(wall) || wall+0<=0)exit 1
  for(i=1;i<=required;i++) {
    name=names[i]
    if(raw[name]!=1 || count[name]!=samples)exit 1
    if(kind=="percent") {
      delta=weighted_duration[name]-duration
      if(weighted[name]!=1 || !numeric(weighted_duration[name]) || duration+0<=0 || delta>1 || delta< -1)exit 1
      rows=rows "<br/>" name ": " mean[name] " percent (GpuTime-weighted API mean)"
    } else if(kind=="bytes") {
      rows=rows "<br/>" name ": " sprintf("%.0f bytes (%.3f GB)",value[name],value[name]/1e9) "; samples=" samples
    } else {
      total+=value[name]
      rows=rows "<br/>" name ": " value[name] " events; samples=" samples
    }
  }
  print "    oa_" group "[\"" group "; GPU-wide synchronized workload window"
  print "      <br/>Recorded GpuTime=" duration " " unit "; samples=" samples "; sampling period=" period " ns"
  print "      <br/>Window wall=" wall " seconds; source=Intel runtime Level Zero time-based OA"
  if(startup_wall!="") print "      <br/>Replay startup_wall_ms=" startup_wall " (instrumented additional initialization)"
  if(kind=="events") print "      <br/>" event " total across banks 0-7=" sprintf("%.17g",total) " events"
  print "      " rows "\"]"
}
