. "${W:?set W to the work folder that holds backup/, src/ and out/}/src/extract.sh" > /dev/null
set -e
S=$W/src; cd /tmp/aa
for p in system product system_ext; do umount $p; [ -e $W/backup/stock-$p.img ] || cp $p.img $W/backup/stock-$p.img; cp $W/backup/stock-$p.img $p.img; mount -o loop,rw $p.img $p; done
while read -r f; do f=$(echo "$f" | tr -d '\r'); [ -n "$f" ] || continue; [ -e "$f" ] || { echo "MISSING $f"; exit 1; }; rm -rf "$f"; done < $S/remove.txt
A=system/system/app/OpenHeadunit; mkdir -p $A/lib/arm64 system/system/etc/androidauto system/system/etc/default-permissions
cp $S/OpenHeadunit.apk $A/; cp $S/lib/*.so $A/lib/arm64/
for f in setup.sh aa_setup.rc default-permissions-androidauto.xml adb_keys; do tr -d '\r' < $S/$f > /tmp/aa/$f; done
cp setup.sh system/system/etc/androidauto/setup.sh; cp aa_setup.rc system/system/etc/init/aa_setup.rc
cp default-permissions-androidauto.xml system/system/etc/default-permissions/; cp adb_keys system/adb_keys
printf '\n# Keep USB debugging reachable: this build has no setup wizard.\npersist.sys.usb.config=adb\n' >> system/system/build.prop
N="$A $A/lib $A/lib/arm64 system/system/etc/androidauto system/system/etc/default-permissions"
chmod 755 $N; chown 0:0 $N
F="$A/OpenHeadunit.apk $(ls $A/lib/arm64/*.so) system/system/etc/androidauto/setup.sh system/system/etc/init/aa_setup.rc system/system/etc/default-permissions/default-permissions-androidauto.xml system/adb_keys"
chmod 644 $F; chown 0:0 $F; sync
for p in system product system_ext; do umount $p; done
printf 'u:object_r:system_file:s0\0' > lab.sys; printf 'u:object_r:adb_keys_file:s0\0' > lab.adb
for f in $N $F; do t=/${f#system/}; l=lab.sys; [ $t = /adb_keys ] && l=lab.adb; debugfs -w -R "ea_set -f /tmp/aa/$l $t security.selinux" system.img 2>&1 | grep -v '^debugfs ' || true; done
for p in system product system_ext; do e2fsck -fy $p.img | tail -1; e2fsck -fn $p.img >/dev/null; cp $p.img $W/out/$p.img; done
cd $W/out; sha256sum *.img > SHA256SUMS; cat SHA256SUMS; cd $W/backup; sha256sum stock-*.img > STOCK-SHA256SUMS; echo BUILD-OK
