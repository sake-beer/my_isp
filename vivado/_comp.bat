set errorlevel=0
call xvlog -prj source.prj -log log/xvlog.log -i ../rtl -i ../rtl/package -i ../rtl_sim
call xsc -work work -f dpi.list
call xelab top -debug all -log log/xelab.log
