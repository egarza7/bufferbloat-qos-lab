#!/bin/bash
# usage: sudo ./lab-queue.sh bloat|fix|off
IF=enp0s1
tc qdisc del dev $IF root 2>/dev/null
[ "$1" = off ] && exit 0
tc qdisc add dev $IF root handle 1: htb default 20
tc class add dev $IF parent 1: classid 1:10 htb rate 10mbit ceil 10mbit
tc class add dev $IF parent 1: classid 1:20 htb rate 900mbit
if [ "$1" = bloat ]; then
  tc qdisc add dev $IF parent 1:10 handle 10: bfifo limit 500000
else
  tc qdisc add dev $IF parent 1:10 handle 10: fq_codel
fi
tc filter add dev $IF parent 1: protocol ip prio 1 u32 match ip dst 192.168.10.0/24 flowid 1:10
tc filter add dev $IF parent 1: protocol ip prio 1 u32 match ip dst 192.168.20.0/24 flowid 1:10
