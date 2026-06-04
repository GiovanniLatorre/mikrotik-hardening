# RB750Gr3 hEX Home - Simples + Seguro (sem VLANs) - RouterOS 7.22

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
/interface bridge port add bridge=bridge-lan interface=ether3
/interface bridge port add bridge=bridge-lan interface=ether4
/interface bridge port add bridge=bridge-lan interface=ether5

# 5. INTERFACE LISTS
/interface list add name=WAN
/interface list add name=LAN
/interface list member add interface=ether1 list=WAN
/interface list member add interface=bridge-lan list=LAN

# 6. IP
/ip address add address=192.168.10.1/24 interface=bridge-lan
/ip dhcp-client add interface=ether1 disabled=no add-default-route=yes use-peer-dns=no use-peer-ntp=no

# 7. DNS
/ip dns set allow-remote-requests=yes servers=1.1.1.1,1.0.0.1,8.8.8.8 cache-size=2048KiB cache-max-ttl=1d

# 8. DHCP SERVER
/ip pool add name=pool-lan ranges=192.168.10.100-192.168.10.254
/ip dhcp-server add name=dhcp-lan interface=bridge-lan address-pool=pool-lan lease-time=12h disabled=no
/ip dhcp-server network add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1

# 9. NAT
/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade

# 10. FIREWALL INPUT
/ip firewall filter add chain=input action=accept connection-state=established,related,untracked
/ip firewall filter add chain=input action=drop connection-state=invalid
/ip firewall filter add chain=input action=accept protocol=icmp in-interface-list=LAN
/ip firewall filter add chain=input action=drop protocol=icmp in-interface-list=WAN
/ip firewall filter add chain=input action=accept protocol=udp dst-port=53 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=53 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=udp dst-port=67 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=8291 in-interface-list=LAN
/ip firewall filter add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=LAN
/ip firewall filter add chain=input action=drop

# 11. FIREWALL FORWARD
/ip firewall filter add chain=forward action=accept connection-state=established,related,untracked
/ip firewall filter add chain=forward action=drop connection-state=invalid
/ip firewall filter add chain=forward action=accept in-interface-list=LAN out-interface-list=WAN
/ip firewall filter add chain=forward action=drop

# 12. FIREWALL RAW BOGONS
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

# 13. SERVICOS
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip service set winbox address=192.168.10.0/24
/ip service set ssh address=192.168.10.0/24

# 14. NEIGHBOR DISCOVERY
/ip neighbor discovery-settings set discover-interface-list=LAN

# 15. MAC SERVER
/tool mac-server set allowed-interface-list=LAN
/tool mac-server mac-winbox set allowed-interface-list=LAN

# 16. DESABILITAR SERVICOS
/tool bandwidth-server set enabled=no
/ip proxy set enabled=no
/ip socks set enabled=no
/ip upnp set enabled=no

# 17. SSH
/ip ssh set strong-crypto=yes forwarding-enabled=no

# 18. LOGGING
/system logging add topics=firewall action=memory
/system logging add topics=critical action=memory
/system logging add topics=error action=memory

# 19. PERFORMANCE
/ip settings set tcp-syncookies=yes
/ip firewall connection tracking set tcp-established-timeout=1d tcp-close-timeout=10s tcp-close-wait-timeout=10s tcp-fin-wait-timeout=10s tcp-time-wait-timeout=10s udp-timeout=10s udp-stream-timeout=3m

# 20. UPDATES
/system package update set channel=long-term
