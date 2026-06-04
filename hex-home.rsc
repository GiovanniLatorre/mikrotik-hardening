# RB750Gr3 hEX Home - VLANs + Hardening - RouterOS 7.22

# 1. SISTEMA
/system identity set name="hEX-Home"
/system clock set time-zone-name=America/Sao_Paulo
/system ntp client set enabled=yes
/system ntp client servers add address=time.cloudflare.com
/system ntp client servers add address=time.google.com

# 2. USUARIO
/user add name=myadmin group=full password="TROQUE-ESTA-SENHA-AGORA"
/user set [find name=admin] disabled=yes

# 3. BRIDGE
/interface bridge add name=bridge-lan protocol-mode=none

# 4. BRIDGE PORTS
/interface bridge port add bridge=bridge-lan interface=ether3 pvid=10
/interface bridge port add bridge=bridge-lan interface=ether4 pvid=20
/interface bridge port add bridge=bridge-lan interface=ether5 pvid=99

# 5. BRIDGE VLAN TABLE
/interface bridge vlan add bridge=bridge-lan tagged=bridge-lan untagged=ether3 vlan-ids=10
/interface bridge vlan add bridge=bridge-lan tagged=bridge-lan untagged=ether4 vlan-ids=20
/interface bridge vlan add bridge=bridge-lan tagged=bridge-lan,ether3 vlan-ids=30
/interface bridge vlan add bridge=bridge-lan tagged=bridge-lan,ether3 vlan-ids=40
/interface bridge vlan add bridge=bridge-lan tagged=bridge-lan untagged=ether5 vlan-ids=99

# 6. VLAN INTERFACES
/interface vlan add interface=bridge-lan name=vlan10-lan vlan-id=10
/interface vlan add interface=bridge-lan name=vlan20-cftv-cabo vlan-id=20
/interface vlan add interface=bridge-lan name=vlan30-cftv-wifi vlan-id=30
/interface vlan add interface=bridge-lan name=vlan40-iot vlan-id=40
/interface vlan add interface=bridge-lan name=vlan99-mgmt vlan-id=99

# 7. INTERFACE LISTS
/interface list add name=WAN
/interface list add name=LAN
/interface list add name=MGMT
/interface list add name=IOT
/interface list add name=CFTV
/interface list add name=INTERNAL
/interface list member add interface=ether1 list=WAN
/interface list member add interface=vlan10-lan list=LAN
/interface list member add interface=vlan10-lan list=INTERNAL
/interface list member add interface=vlan99-mgmt list=MGMT
/interface list member add interface=vlan99-mgmt list=INTERNAL
/interface list member add interface=vlan40-iot list=IOT
/interface list member add interface=vlan40-iot list=INTERNAL
/interface list member add interface=vlan20-cftv-cabo list=CFTV
/interface list member add interface=vlan20-cftv-cabo list=INTERNAL
/interface list member add interface=vlan30-cftv-wifi list=CFTV
/interface list member add interface=vlan30-cftv-wifi list=INTERNAL

# 8. IP ADDRESSES
/ip address add address=192.168.10.1/24 interface=vlan10-lan
/ip address add address=192.168.20.1/24 interface=vlan20-cftv-cabo
/ip address add address=192.168.30.1/24 interface=vlan30-cftv-wifi
/ip address add address=192.168.40.1/24 interface=vlan40-iot
/ip address add address=192.168.99.1/24 interface=vlan99-mgmt

# 9. DHCP CLIENT WAN
/ip dhcp-client add interface=ether1 disabled=no add-default-route=yes use-peer-dns=no use-peer-ntp=no

# 10. DNS
/ip dns set allow-remote-requests=yes servers=1.1.1.1,1.0.0.1,8.8.8.8 cache-size=2048KiB cache-max-ttl=1d

# 11. DHCP POOLS
/ip pool add name=pool-lan ranges=192.168.10.100-192.168.10.254
/ip pool add name=pool-cftv-cabo ranges=192.168.20.100-192.168.20.200
/ip pool add name=pool-cftv-wifi ranges=192.168.30.100-192.168.30.200
/ip pool add name=pool-iot ranges=192.168.40.100-192.168.40.200
/ip pool add name=pool-mgmt ranges=192.168.99.100-192.168.99.110

# 12. DHCP SERVERS
/ip dhcp-server add name=dhcp-lan interface=vlan10-lan address-pool=pool-lan lease-time=12h disabled=no
/ip dhcp-server add name=dhcp-cftv-cabo interface=vlan20-cftv-cabo address-pool=pool-cftv-cabo lease-time=1d disabled=no
/ip dhcp-server add name=dhcp-cftv-wifi interface=vlan30-cftv-wifi address-pool=pool-cftv-wifi lease-time=1d disabled=no
/ip dhcp-server add name=dhcp-iot interface=vlan40-iot address-pool=pool-iot lease-time=1d disabled=no
/ip dhcp-server add name=dhcp-mgmt interface=vlan99-mgmt address-pool=pool-mgmt lease-time=1h disabled=no

# 13. DHCP NETWORKS
/ip dhcp-server network add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1
/ip dhcp-server network add address=192.168.20.0/24 gateway=192.168.20.1 dns-server=192.168.20.1
/ip dhcp-server network add address=192.168.30.0/24 gateway=192.168.30.1 dns-server=192.168.30.1
/ip dhcp-server network add address=192.168.40.0/24 gateway=192.168.40.1 dns-server=192.168.40.1
/ip dhcp-server network add address=192.168.99.0/24 gateway=192.168.99.1 dns-server=192.168.99.1

# 14. NAT
/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade

# 15. FIREWALL INPUT
/ip firewall filter add chain=input action=accept connection-state=established,related,untracked
/ip firewall filter add chain=input action=drop connection-state=invalid
/ip firewall filter add chain=input action=accept in-interface-list=MGMT
/ip firewall filter add chain=input action=accept protocol=icmp in-interface-list=INTERNAL
/ip firewall filter add chain=input action=drop protocol=icmp in-interface-list=WAN
/ip firewall filter add chain=input action=accept protocol=udp dst-port=53 in-interface-list=INTERNAL
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=53 in-interface-list=INTERNAL
/ip firewall filter add chain=input action=accept protocol=udp dst-port=67 in-interface-list=INTERNAL
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=8291 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=8291 in-interface-list=MGMT
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=MGMT
/ip firewall filter add chain=input action=drop

# 16. FIREWALL FORWARD
/ip firewall filter add chain=forward action=accept connection-state=established,related,untracked
/ip firewall filter add chain=forward action=drop connection-state=invalid
/ip firewall filter add chain=forward action=accept in-interface-list=LAN
/ip firewall filter add chain=forward action=accept in-interface-list=MGMT
/ip firewall filter add chain=forward action=accept in-interface-list=CFTV out-interface-list=WAN
/ip firewall filter add chain=forward action=accept in-interface-list=IOT out-interface-list=WAN
/ip firewall filter add chain=forward action=drop

# 17. FIREWALL RAW BOGONS
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=0.0.0.0/8
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=10.0.0.0/8
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=100.64.0.0/10
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=127.0.0.0/8
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=169.254.0.0/16
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=172.16.0.0/12
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=192.0.0.0/24
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=192.0.2.0/24
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=192.168.0.0/16
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=198.18.0.0/15
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=198.51.100.0/24
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=203.0.113.0/24
/ip firewall raw add chain=prerouting action=drop in-interface-list=WAN src-address=224.0.0.0/3

# 18. SERVICOS
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip service set winbox address=192.168.10.0/24,192.168.99.0/24
/ip service set ssh address=192.168.10.0/24,192.168.99.0/24

# 19. NEIGHBOR DISCOVERY
/ip neighbor discovery-settings set discover-interface-list=INTERNAL

# 20. MAC SERVER
/tool mac-server set allowed-interface-list=INTERNAL
/tool mac-server mac-winbox set allowed-interface-list=INTERNAL

# 21. DESABILITAR SERVICOS
/tool bandwidth-server set enabled=no
/ip proxy set enabled=no
/ip socks set enabled=no
/ip upnp set enabled=no

# 22. SSH
/ip ssh set strong-crypto=yes forwarding-enabled=no

# 23. LOGGING
/system logging add topics=firewall action=memory
/system logging add topics=critical action=memory
/system logging add topics=error action=memory

# 24. PERFORMANCE
/ip settings set tcp-syncookies=yes
/ip firewall connection tracking set tcp-established-timeout=1d tcp-close-timeout=10s tcp-close-wait-timeout=10s tcp-fin-wait-timeout=10s tcp-time-wait-timeout=10s udp-timeout=10s udp-stream-timeout=3m

# 25. UPDATES
/system package update set channel=long-term

# 26. VLAN FILTERING - ULTIMO PASSO
/interface bridge set bridge-lan vlan-filtering=yes
