# Logiciels tiers — VPN TI MBI

- libXray : projet officiel XTLS, licence MIT.
- Xray-core : moteur intégré par libXray, licence Mozilla Public License 2.0 (MPL-2.0).
- Sources libXray épinglées : commit 8c213f5d626af7df39b0878773c4fc960dbf28e4.
- Xray-core est verrouillé par le go.mod de ce commit.
- Le moteur est compilé depuis les sources pendant GitHub Actions ; aucun binaire externe non vérifié n'est committé.
- Les notices de licence doivent être conservées avec l'application. Les fichiers couverts par MPL-2.0 et leurs modifications doivent être rendus accessibles sous MPL-2.0.
- Aucun serveur ou profil VPN n'est embarqué.
- Licences officielles : https://github.com/XTLS/libXray/blob/main/LICENSE et https://github.com/XTLS/Xray-core/blob/main/LICENSE
