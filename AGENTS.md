# Convencions del projecte: Plataforma de la colla (colla.lab)

- **Idioma:** Tota la documentació, especificacions d'OpenSpec, missatges de commit i comentaris s'han d'escriure en **català**.
- **Xarxa Docker:** Tots els serveis han de pertànyer a la xarxa `172.30.0.0/24` amb les adreces IP assignades.
- **Imatges i Compose:**
  - No utilitzar `docker build` o imatges personalitzades.
  - No incloure la clau `name:` al nivell arrel del `docker-compose.yml`.
  - No utilitzar volums amb nom (`named volumes`)
  - Publicar únicament els ports indicats.
- **Flux de treball:** S'utilitza OpenSpec. Cada bloc funcional correspon a un `change` específic que s'ha de proposar, aplicar, verificar i arxivar.