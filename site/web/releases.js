// Liste des ISO publiées, lue dans releases.json (mis à jour par
// scripts/publish-iso.sh). Aucun traceur, aucune requête vers un tiers.
(function () {
  "use strict";
  var zone = document.getElementById("versions");

  function el(nom, attributs, enfants) {
    var n = document.createElement(nom);
    Object.keys(attributs || {}).forEach(function (k) { n.setAttribute(k, attributs[k]); });
    (enfants || []).forEach(function (e) {
      n.appendChild(typeof e === "string" ? document.createTextNode(e) : e);
    });
    return n;
  }

  function carte(v, recente) {
    var c = el("div", { "class": "carte" }, [
      el("h3", {}, ["XanaOS " + v.version + (recente ? " (dernière)" : "")]),
      el("p", {}, [v.date + (v.taille ? " · " + v.taille : "") + " · amd64"])
    ]);
    if (v.notes) c.appendChild(el("p", {}, [v.notes]));
    c.appendChild(el("p", {}, [el("a", { "class": recente ? "bouton" : "bouton secondaire", href: v.iso }, ["Télécharger l'ISO"])]));
    c.appendChild(el("p", { "class": "empreinte" }, ["SHA-256 : ", el("code", {}, [v.sha256])]));
    return c;
  }

  fetch("releases.json", { cache: "no-cache" })
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(function (donnees) {
      zone.textContent = "";
      var versions = donnees.versions || [];
      if (!versions.length) {
        zone.appendChild(el("div", { "class": "carte" }, [
          el("h3", {}, ["Bientôt disponible"]),
          el("p", {}, [donnees.message || "Aucune ISO publique pour le moment."])
        ]));
        return;
      }
      versions.forEach(function (v, i) { zone.appendChild(carte(v, i === 0)); });
    })
    .catch(function () {
      zone.textContent = "";
      zone.appendChild(el("div", { "class": "carte" }, [el("p", {}, ["Liste des versions indisponible."])]));
    });
})();
