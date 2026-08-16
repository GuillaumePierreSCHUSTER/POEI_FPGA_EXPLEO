## Cora Z7-10 Rev. B - TP03 - top_fsm
##
## Top-level attendu : top_fsm
## Ports : clk, reset, restart, led_r, led_g, led_b
##
## Important : l'horloge physique de la carte est de 125 MHz (periode 8 ns).
## Le generic G_COUNT_MAX = 200 000 000 produit donc 1,6 s sur la carte.
## Pour conserver une temporisation de 2 s a 125 MHz, utiliser 250 000 000.
## Le sujet demande 100 MHz : le choix final doit etre valide avec le formateur.

## ---------------------------------------------------------------------------
## Horloge PL - H16 - 125 MHz
## ---------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports {clk}]
create_clock -name sys_clk_pin -period 8.000 -waveform {0.000 4.000} [get_ports {clk}]

## ---------------------------------------------------------------------------
## Boutons
## ---------------------------------------------------------------------------
## BTN0 : reset actif a l'etat haut au niveau top
set_property -dict { PACKAGE_PIN D20 IOSTANDARD LVCMOS33 } [get_ports {reset}]

## BTN1 : restart synchrone actif a l'etat haut
set_property -dict { PACKAGE_PIN D19 IOSTANDARD LVCMOS33 } [get_ports {restart}]

## ---------------------------------------------------------------------------
## LED RGB 0
## ---------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN N15 IOSTANDARD LVCMOS33 } [get_ports {led_r}]
set_property -dict { PACKAGE_PIN G17 IOSTANDARD LVCMOS33 } [get_ports {led_g}]
set_property -dict { PACKAGE_PIN L15 IOSTANDARD LVCMOS33 } [get_ports {led_b}]

## ---------------------------------------------------------------------------
## Aucun bloc ILA n'est cree dans ce fichier.
## Ajouter les sondes apres validation de la simulation et de l'implementation.
## ---------------------------------------------------------------------------
