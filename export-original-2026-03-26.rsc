# 2026-03-26 22:05:21 by RouterOS 7.22
# software id = Y6XV-32BD
#
# model = RB750Gr3
# serial number = HK60ASGT2GF
/interface bridge
add name=bridge-lan
/ip pool
add name=pool10 ranges=192.168.10.100-192.168.10.200
add name=pool40 ranges=192.168.40.100-192.168.40.200
add name=pool30 ranges=192.168.30.100-192.168.30.200
/ip dhcp-server
add address-pool=pool10 interface=bridge-lan name=dhcp10
/interface bridge port
add bridge=bridge-lan interface=ether3
add bridge=bridge-lan interface=ether4
add bridge=bridge-lan interface=ether5
/ip address
add address=192.168.10.1/24 interface=bridge-lan network=192.168.10.0
/ip dhcp-client
add interface=ether1 name=client1
/ip dhcp-server network
add address=192.168.10.0/24 dns-server=1.1.1.1,8.8.8.8 gateway=192.168.10.1
add address=192.168.30.0/24 dns-server=1.1.1.1,8.8.8.8 gateway=192.168.30.1
add address=192.168.40.0/24 dns-server=1.1.1.1,8.8.8.8 gateway=192.168.40.1
/ip dns
set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8
/ip firewall nat
add action=masquerade chain=srcnat out-interface=ether1
/system clock
set time-zone-name=America/Sao_Paulo
