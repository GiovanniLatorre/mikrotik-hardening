# ============================================================================
# MikroTik RB750Gr3 (hEX) - Home Network with VLANs + Hardening
# RouterOS 7.x | Aplicar após reset com no-defaults
# ============================================================================
#
# TOPOLOGIA FISICA:
#   ether1 → WAN (Vivo DMZ no modem Askey)
#   ether2 → WAN2 (reservada para segundo link futuro)
#   ether3 → Trunk: Switch PoE → 2x EAP225 (SSIDs com VLAN tag)
#   ether4 → Access VLAN 20: Switch → Câmeras Intelbras + DVR
#   ether5 → Access VLAN 99: Porta de management/pânico
#
# VLANs:
#   VLAN 10 → LAN         192.168.10.0/24  (Casa - PCs, celulares)
#   VLAN 20 → CFTV Cabo   192.168.20.0/24  (Intelbras cabeadas + DVR)
#   VLAN 30 → CFTV WiFi   192.168.30.0/24  (TP-Link Tapo WiFi)
#   VLAN 40 → IoT         192.168.40.0/24  (IoT + Smart TVs)
#   VLAN 99 → Management  192.168.99.0/24  (acesso emergência)
#
# POLITICA DE ACESSO:
#   LAN (10)  → Internet ✓  | Outras VLANs ✓ (pode gerenciar tudo)
#   MGMT (99) → Internet ✓  | Outras VLANs ✓ | Router ✓ (acesso total)
#   CFTV (20) → Internet ✓  | Outras VLANs ✗ (isolada, app via cloud)
#   CFTV (30) → Internet ✓  | Outras VLANs ✗ (isolada, app via cloud)
#   IoT  (40) → Internet ✓  | Outras VLANs ✗ (isolada)
#
# COMO APLICAR:
#   1. No WinBox, faça upload deste arquivo em Files
#   2. No Terminal, execute:
#      /system reset-configuration no-defaults=yes run-after-reset=rb750gr3-vlan-final.rsc
#   3. Aguarde o reboot (~1 min)
#   4. Conecte um cabo na ether5 e acesse 192.168.99.1 via WinBox
#
# ============================================================================


# ============================================================================
# 1. SISTEMA
# ============================================================================

/system identity set name="hEX-Home"
/system clock set time-zone-name=America/Sao_Paulo
/system ntp client set enabled=yes
/system ntp client servers add address=time.cloudflare.com
/system ntp client servers add address=time.google.com


# ============================================================================
# 2. USUARIO - Criar admin e desabilitar conta padrão
# ============================================================================
# >>> TROQUE A SENHA ABAIXO ANTES DE APLICAR <<<

/user add name=myadmin group=full password="TROQUE-ESTA-SENHA-AGORA"
/user set [find name=admin] disabled=yes


# ============================================================================
# 3. BRIDGE (vlan-filtering será habilitado no FINAL do script)
# ============================================================================

/interface bridge add name=bridge-lan protocol-mode=none


# ============================================================================
# 4. BRIDGE PORTS com PVID
# ============================================================================

/interface bridge port
add bridge=bridge-lan interface=ether3 pvid=10 comment="Trunk: APs EAP225"
add bridge=bridge-lan interface=ether4 pvid=20 comment="Access: CFTV Intelbras"
add bridge=bridge-lan interface=ether5 pvid=99 comment="Access: Management"


# ============================================================================
# 5. BRIDGE VLAN TABLE
# ============================================================================
# tagged   = porta envia/recebe frames com tag VLAN
# untagged = porta remove tag na saída, aceita sem tag na entrada (via PVID)
# bridge-lan tagged em todas = router participa de todas as VLANs (para rotear)

/interface bridge vlan
add bridge=bridge-lan tagged=bridge-lan untagged=ether3 vlan-ids=10 \
    comment="LAN - Casa (untagged=ether3 para management dos APs)"
add bridge=bridge-lan tagged=bridge-lan untagged=ether4 vlan-ids=20 \
    comment="CFTV Intelbras (cabeadas + DVR)"
add bridge=bridge-lan tagged=bridge-lan,ether3 vlan-ids=30 \
    comment="CFTV Tapo (WiFi)"
add bridge=bridge-lan tagged=bridge-lan,ether3 vlan-ids=40 \
    comment="IoT + Smart TVs"
add bridge=bridge-lan tagged=bridge-lan untagged=ether5 vlan-ids=99 \
    comment="Management"


# ============================================================================
# 6. VLAN INTERFACES (para roteamento)
# ============================================================================

/interface vlan
add interface=bridge-lan name=vlan10-lan vlan-id=10
add interface=bridge-lan name=vlan20-cftv-cabo vlan-id=20
add interface=bridge-lan name=vlan30-cftv-wifi vlan-id=30
add interface=bridge-lan name=vlan40-iot vlan-id=40
add interface=bridge-lan name=vlan99-mgmt vlan-id=99


# ============================================================================
# 7. INTERFACE LISTS
# ============================================================================

/interface list
add name=WAN
add name=LAN
add name=MGMT
add name=IOT
add name=CFTV
add name=INTERNAL comment="Todas as VLANs internas"

/interface list member
add interface=ether1      list=WAN
add interface=vlan10-lan  list=LAN
add interface=vlan10-lan  list=INTERNAL
add interface=vlan99-mgmt list=MGMT
add interface=vlan99-mgmt list=INTERNAL
add interface=vlan40-iot  list=IOT
add interface=vlan40-iot  list=INTERNAL
add interface=vlan20-cftv-cabo list=CFTV
add interface=vlan20-cftv-cabo list=INTERNAL
add interface=vlan30-cftv-wifi list=CFTV
add interface=vlan30-cftv-wifi list=INTERNAL


# ============================================================================
# 8. IP - Endereços gateway em cada VLAN
# ============================================================================

/ip address
add address=192.168.10.1/24 interface=vlan10-lan  comment="Gateway LAN"
add address=192.168.20.1/24 interface=vlan20-cftv-cabo comment="Gateway CFTV Cabo"
add address=192.168.30.1/24 interface=vlan30-cftv-wifi comment="Gateway CFTV WiFi"
add address=192.168.40.1/24 interface=vlan40-iot  comment="Gateway IoT"
add address=192.168.99.1/24 interface=vlan99-mgmt comment="Gateway Management"


# ============================================================================
# 9. DHCP CLIENT (WAN)
# ============================================================================

/ip dhcp-client add interface=ether1 disabled=no comment="WAN Vivo" \
    add-default-route=yes use-peer-dns=no use-peer-ntp=no


# ============================================================================
# 10. DNS
# ============================================================================

/ip dns set allow-remote-requests=yes servers=1.1.1.1,1.0.0.1,8.8.8.8 \
    cache-size=2048KiB cache-max-ttl=1d


# ============================================================================
# 11. DHCP POOLS
# ============================================================================

/ip pool
add name=pool-lan  ranges=192.168.10.100-192.168.10.254
add name=pool-cftv-cabo ranges=192.168.20.100-192.168.20.200
add name=pool-cftv-wifi ranges=192.168.30.100-192.168.30.200
add name=pool-iot  ranges=192.168.40.100-192.168.40.200
add name=pool-mgmt ranges=192.168.99.100-192.168.99.110


# ============================================================================
# 12. DHCP SERVERS
# ============================================================================

/ip dhcp-server
add name=dhcp-lan  interface=vlan10-lan  address-pool=pool-lan  lease-time=12h disabled=no
add name=dhcp-cftv-cabo interface=vlan20-cftv-cabo address-pool=pool-cftv-cabo lease-time=1d disabled=no
add name=dhcp-cftv-wifi interface=vlan30-cftv-wifi address-pool=pool-cftv-wifi lease-time=1d disabled=no
add name=dhcp-iot  interface=vlan40-iot  address-pool=pool-iot  lease-time=1d disabled=no
add name=dhcp-mgmt interface=vlan99-mgmt address-pool=pool-mgmt lease-time=1h disabled=no


# ============================================================================
# 13. DHCP NETWORKS (DNS aponta pro router = cache local)
# ============================================================================

/ip dhcp-server network
add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1 \
    comment="LAN"
add address=192.168.20.0/24 gateway=192.168.20.1 dns-server=192.168.20.1 \
    comment="CFTV Cabo"
add address=192.168.30.0/24 gateway=192.168.30.1 dns-server=192.168.30.1 \
    comment="CFTV WiFi"
add address=192.168.40.0/24 gateway=192.168.40.1 dns-server=192.168.40.1 \
    comment="IoT"
add address=192.168.99.0/24 gateway=192.168.99.1 dns-server=192.168.99.1 \
    comment="Management"


# ============================================================================
# 14. NAT
# ============================================================================

/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade \
    comment="NAT masquerade para internet"


# ============================================================================
# 15. FIREWALL - INPUT (tráfego PARA o router)
# ============================================================================

/ip firewall filter

# -- Established / Related --
add chain=input action=accept connection-state=established,related,untracked \
    comment="INPUT: Accept established/related"

# -- Drop invalid logo cedo --
add chain=input action=drop connection-state=invalid \
    comment="INPUT: Drop invalid"

# -- Management (porta pânico) - acesso total ao router --
add chain=input action=accept in-interface-list=MGMT \
    comment="INPUT: MGMT full access (porta panico)"

# -- ICMP --
add chain=input action=accept protocol=icmp in-interface-list=INTERNAL \
    comment="INPUT: ICMP from internal"
add chain=input action=drop protocol=icmp in-interface-list=WAN \
    comment="INPUT: Drop ICMP from WAN"

# -- DNS de todas as VLANs internas --
add chain=input action=accept protocol=udp dst-port=53 in-interface-list=INTERNAL \
    comment="INPUT: DNS UDP from internal"
add chain=input action=accept protocol=tcp dst-port=53 in-interface-list=INTERNAL \
    comment="INPUT: DNS TCP from internal"

# -- DHCP de todas as VLANs internas --
add chain=input action=accept protocol=udp dst-port=67 in-interface-list=INTERNAL \
    comment="INPUT: DHCP from internal"

# -- WinBox e SSH somente de LAN e MGMT --
add chain=input action=accept protocol=tcp dst-port=8291 in-interface-list=LAN \
    comment="INPUT: WinBox from LAN"
add chain=input action=accept protocol=tcp dst-port=8291 in-interface-list=MGMT \
    comment="INPUT: WinBox from MGMT"
add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=LAN \
    comment="INPUT: SSH from LAN"
add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=MGMT \
    comment="INPUT: SSH from MGMT"

# -- Drop tudo o resto --
add chain=input action=drop \
    comment="INPUT: Drop all other"


# ============================================================================
# 16. FIREWALL - FORWARD (tráfego ATRAVÉS do router)
# ============================================================================

# -- Established / Related --
add chain=forward action=accept connection-state=established,related,untracked \
    comment="FWD: Accept established/related"

# -- Drop invalid --
add chain=forward action=drop connection-state=invalid \
    comment="FWD: Drop invalid"

# -- LAN pode ir para qualquer lugar (internet + outras VLANs) --
add chain=forward action=accept in-interface-list=LAN \
    comment="FWD: LAN to anywhere (internet + VLANs)"

# -- MGMT pode ir para qualquer lugar --
add chain=forward action=accept in-interface-list=MGMT \
    comment="FWD: MGMT to anywhere"

# -- CFTV e IoT: SOMENTE internet (out-interface=WAN bloqueia inter-VLAN) --
add chain=forward action=accept in-interface-list=CFTV out-interface-list=WAN \
    comment="FWD: CFTV to internet only"
add chain=forward action=accept in-interface-list=IOT out-interface-list=WAN \
    comment="FWD: IoT to internet only"

# -- Drop tudo o resto (bloqueia inter-VLAN para redes restritas) --
add chain=forward action=drop \
    comment="FWD: Drop all other"


# ============================================================================
# 17. FIREWALL RAW - Filtro de bogons na WAN
# ============================================================================

/ip firewall raw
add chain=prerouting action=drop in-interface-list=WAN src-address=0.0.0.0/8 \
    comment="Bogon: 0.0.0.0/8"
add chain=prerouting action=drop in-interface-list=WAN src-address=10.0.0.0/8 \
    comment="Bogon: RFC1918 10/8"
add chain=prerouting action=drop in-interface-list=WAN src-address=100.64.0.0/10 \
    comment="Bogon: CGNAT"
add chain=prerouting action=drop in-interface-list=WAN src-address=127.0.0.0/8 \
    comment="Bogon: loopback"
add chain=prerouting action=drop in-interface-list=WAN src-address=169.254.0.0/16 \
    comment="Bogon: link-local"
add chain=prerouting action=drop in-interface-list=WAN src-address=172.16.0.0/12 \
    comment="Bogon: RFC1918 172.16/12"
add chain=prerouting action=drop in-interface-list=WAN src-address=192.0.0.0/24 \
    comment="Bogon: IETF protocol"
add chain=prerouting action=drop in-interface-list=WAN src-address=192.0.2.0/24 \
    comment="Bogon: TEST-NET-1"
add chain=prerouting action=drop in-interface-list=WAN src-address=192.168.0.0/16 \
    comment="Bogon: RFC1918 192.168/16"
add chain=prerouting action=drop in-interface-list=WAN src-address=198.18.0.0/15 \
    comment="Bogon: benchmark"
add chain=prerouting action=drop in-interface-list=WAN src-address=198.51.100.0/24 \
    comment="Bogon: TEST-NET-2"
add chain=prerouting action=drop in-interface-list=WAN src-address=203.0.113.0/24 \
    comment="Bogon: TEST-NET-3"
add chain=prerouting action=drop in-interface-list=WAN src-address=224.0.0.0/3 \
    comment="Bogon: multicast+reserved"


# ============================================================================
# 18. SERVIÇOS - Desabilitar desnecessários, restringir acesso
# ============================================================================

/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=yes
set api disabled=yes
set api-ssl disabled=yes
set winbox address=192.168.10.0/24,192.168.99.0/24
set ssh address=192.168.10.0/24,192.168.99.0/24


# ============================================================================
# 19. NEIGHBOR DISCOVERY - Somente interfaces internas
# ============================================================================

/ip neighbor discovery-settings set discover-interface-list=INTERNAL


# ============================================================================
# 20. MAC SERVER - Somente LAN e MGMT
# ============================================================================

/tool mac-server set allowed-interface-list=INTERNAL
/tool mac-server mac-winbox set allowed-interface-list=INTERNAL
/tool mac-server ping set enabled=no


# ============================================================================
# 21. DESABILITAR SERVIÇOS DESNECESSÁRIOS
# ============================================================================

/tool bandwidth-server set enabled=no
/ip proxy set enabled=no
/ip socks set enabled=no
/ip upnp set enabled=no
/ip cloud set ddns-enabled=no


# ============================================================================
# 22. SSH HARDENING
# ============================================================================

/ip ssh set strong-crypto=yes forwarding-enabled=no


# ============================================================================
# 23. LOGGING
# ============================================================================

/system logging
add topics=firewall action=memory
add topics=critical action=memory
add topics=error action=memory


# ============================================================================
# 24. PERFORMANCE & SEGURANÇA
# ============================================================================

/ip settings set tcp-syncookies=yes

/ip firewall connection tracking set tcp-established-timeout=1d \
    tcp-close-timeout=10s tcp-close-wait-timeout=10s \
    tcp-fin-wait-timeout=10s tcp-time-wait-timeout=10s \
    udp-timeout=10s udp-stream-timeout=3m


# ============================================================================
# 25. ATUALIZAÇÕES
# ============================================================================

/system package update set channel=long-term


# ============================================================================
# 26. HABILITAR VLAN FILTERING *** DEVE SER O ÚLTIMO PASSO ***
# ============================================================================
# Se este comando for executado antes das VLANs estarem configuradas,
# você PERDE acesso ao router. Por isso fica no final.

/interface bridge set bridge-lan vlan-filtering=yes


# ============================================================================
# PRONTO!
#
# Próximos passos:
#   1. Conectar na ether5 → WinBox em 192.168.99.1
#   2. Trocar a senha: /user set myadmin password="SENHA-FORTE"
#   3. Configurar SSIDs no Omada Controller (ver README)
#   4. Atualizar RouterOS:
#        /system package update check-for-updates
#        /system package update install
#   5. Atualizar firmware:
#        /system routerboard upgrade
#        /system reboot
#   6. Verificar: /export compact
# ============================================================================
