# 2026-05-07 07:01:47 by RouterOS 7.22
# software id = Y6XV-32BD
#
# model = RB750Gr3
# serial number = HK60ASGT2GF
/interface bridge
add name=bridge-lan protocol-mode=none
/interface pppoe-client
add add-default-route=yes comment="WAN Vivo PPPoE" disabled=no interface=\
    ether2 name=pppoe-out1 user=cliente@cliente
/interface list
add name=WAN
add name=LAN
/ip pool
add name=pool-lan ranges=192.168.10.100-192.168.10.254
/ip dhcp-server
add address-pool=pool-lan interface=bridge-lan lease-time=12h name=dhcp-lan
/interface bridge port
add bridge=bridge-lan interface=ether3
add bridge=bridge-lan interface=ether4
add bridge=bridge-lan interface=ether5
/ip firewall connection tracking
set udp-timeout=10s
/ip neighbor discovery-settings
set discover-interface-list=LAN
/ip settings
set tcp-syncookies=yes
/interface list member
add interface=ether1 list=WAN
add interface=bridge-lan list=LAN
add interface=pppoe-out1 list=WAN
/ip address
add address=192.168.10.1/24 interface=bridge-lan network=192.168.10.0
/ip dhcp-client
# Interface not active
add interface=ether1 name=client1 use-peer-dns=no use-peer-ntp=no
/ip dhcp-server network
add address=192.168.10.0/24 dns-server=192.168.10.1 gateway=192.168.10.1
/ip dns
set allow-remote-requests=yes cache-max-ttl=1d servers=\
    1.1.1.1,1.0.0.1,8.8.8.8
/ip firewall filter
add action=accept chain=input connection-state=established,related,untracked
add action=drop chain=input connection-state=invalid
add action=accept chain=input in-interface-list=LAN protocol=icmp
add action=drop chain=input in-interface-list=WAN protocol=icmp
add action=accept chain=input dst-port=53 in-interface-list=LAN protocol=udp
add action=accept chain=input dst-port=53 in-interface-list=LAN protocol=tcp
add action=accept chain=input dst-port=67 in-interface-list=LAN protocol=udp
add action=accept chain=input dst-port=8291 in-interface-list=LAN protocol=\
    tcp
add action=accept chain=input dst-port=22 in-interface-list=LAN protocol=tcp
add action=drop chain=input
add action=fasttrack-connection chain=forward connection-state=\
    established,related
add action=accept chain=forward connection-state=\
    established,related,untracked
add action=drop chain=forward connection-state=invalid
add action=accept chain=forward in-interface-list=LAN out-interface-list=WAN
add action=drop chain=forward
/ip firewall mangle
add action=change-mss chain=forward comment="PPPoE: MSS clamp" new-mss=\
    clamp-to-pmtu protocol=tcp tcp-flags=syn tcp-mss=1453-65535
/ip firewall nat
add action=masquerade chain=srcnat out-interface-list=WAN
/ip firewall raw
add action=drop chain=prerouting in-interface-list=WAN src-address=0.0.0.0/8
add action=drop chain=prerouting in-interface-list=WAN src-address=10.0.0.0/8
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    100.64.0.0/10
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    127.0.0.0/8
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    169.254.0.0/16
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    172.16.0.0/12
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    192.0.0.0/24
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    192.0.2.0/24
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    192.168.0.0/16
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    198.18.0.0/15
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    198.51.100.0/24
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    203.0.113.0/24
add action=drop chain=prerouting in-interface-list=WAN src-address=\
    224.0.0.0/3
/ip service
set ftp disabled=yes
set ssh address=192.168.10.0/24
set telnet disabled=yes
set www disabled=yes
set winbox address=192.168.10.0/24
set api disabled=yes
set api-ssl disabled=yes
/ip ssh
set strong-crypto=yes
/system clock
set time-zone-name=America/Sao_Paulo
/system identity
set name=hEX-Home
/system logging
add topics=firewall
add topics=critical
add topics=error
/system ntp client
set enabled=yes
/system ntp client servers
add address=time.cloudflare.com
add address=time.google.com
/system package update
set channel=long-term
/tool bandwidth-server
set enabled=no
/tool mac-server
set allowed-interface-list=LAN
/tool mac-server mac-winbox
set allowed-interface-list=LAN
