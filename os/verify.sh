W=${W:?set W to the work folder that holds backup/, src/ and out/}
mkdir -p /tmp/v; grep -q " /tmp/v " /proc/mounts || mount -t tmpfs -o size=10G tmpfs /tmp/v; cd /tmp/v
for p in system product system_ext; do
 cp $W/out/$p.img n.img; cp $W/backup/stock-$p.img o.img; mkdir -p n o; mount -o loop,ro n.img n; mount -o loop,ro o.img o
 for d in n o; do (cd $d; find . -type f -exec sha256sum {} + | sort -k2 > ../$d.sum; find . -exec stat -c '%n %a %u:%g %F' {} + | sort > ../$d.st); done
 echo "=== $p: kept-but-changed:"; awk 'NR==FNR{a[$2]=$1;next} ($2 in a)&&a[$2]!=$1{print "  "$2}' o.sum n.sum
 awk 'NR==FNR{k=$1;$1="";a[k]=$0;next} {k=$1;$1="";if((k in a)&&a[k]!=$0)print "  MODE "k a[k]" ->"$0}' o.st n.st | head
 echo "added:"; awk 'NR==FNR{a[$1]=1;next} !($1 in a)' o.st n.st | sed 's/^/  /'
 echo "removed top dirs:"; awk 'NR==FNR{a[$1]=1;next} !($1 in a){print $1}' n.st o.st | grep -E '^\./(system/)?(app|priv-app|overlay|etc)/' | sed -E 's#^(\./(system/)?(app|priv-app)/[^/]+).*#\1#' | sort -u | wc -l
 awk 'NR==FNR{a[$1]=1;next} !($1 in a){print $1}' n.st o.st | grep -vE '^\./(system/)?(app|priv-app|overlay|etc)/' | sed 's/^/  UNEXPECTED removed /'
 umount n o
 # labels: every path, old vs new
 for i in n o; do awk '{print $1}' $i.st | sed 's#^\.##; s#^$#/#' | sed 's#^\(.*\)$#ea_get \1 security.selinux#' > $i.cmd; debugfs -f $i.cmd $i.img 2>/dev/null | awk '/^debugfs: ea_get/{p=$3;next}/selinux|u:object/{print p" "$0}' > $i.lab; done
 echo "labels: new $(wc -l < n.lab)/$(wc -l < n.st) old $(wc -l < o.lab)/$(wc -l < o.st)"
 awk 'NR==FNR{k=$1;$1="";a[k]=$0;next} {k=$1;$1=""; if(!(k in a))print "  new label "k$0; else if(a[k]!=$0)print "  LABEL CHANGED "k a[k]" ->"$0}' o.lab n.lab
done
