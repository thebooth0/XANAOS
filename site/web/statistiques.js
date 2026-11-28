// Agrégats publics du serveur de statistiques (GET /v1/resume).
(function () {
  "use strict";
  var zone = document.getElementById("stats");
  var url = document.querySelector('meta[name="xanaos-stats"]').content;

  var SECTIONS = [
    ["versions", "Version de XanaOS"],
    ["fabricants_gpu", "Carte graphique"],
    ["pilotes_gpu", "Pilote graphique"],
    ["ram", "Mémoire"],
    ["demarrage", "Démarrage"],
    ["secure_boot", "Secure Boot"],
    ["couche_jeu", "Couche jeu installée"],
    ["logiciels_jeu", "Logiciels de jeu"],
    ["pays", "Pays"]
  ];

  function el(nom, classe, texte) {
    var n = document.createElement(nom);
    if (classe) n.className = classe;
    if (texte !== undefined) n.textContent = texte;
    return n;
  }

  function barres(titre, table, total) {
    var carte = el("div", "carte");
    carte.appendChild(el("h3", null, titre));
    var liste = el("ul", "barres");
    var max = Math.max.apply(null, Object.keys(table).map(function (k) { return table[k]; }).concat([1]));
    Object.keys(table).forEach(function (k) {
      var li = el("li");
      li.appendChild(el("span", "libelle", k)).title = k;
      var piste = el("span", "piste");
      var valeur = el("span", "valeur");
      valeur.style.width = Math.round(100 * table[k] / max) + "%";
      piste.appendChild(valeur);
      li.appendChild(piste);
      li.appendChild(el("span", "nombre", total ? Math.round(100 * table[k] / total) + " %" : String(table[k])));
      liste.appendChild(li);
    });
    carte.appendChild(liste);
    return carte;
  }

  fetch(url, { cache: "no-cache" })
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(function (d) {
      zone.textContent = "";
      if (!d.postes_actifs) {
        zone.appendChild(el("p", "note info",
          "Pas encore assez de postes pour publier des chiffres anonymes (au moins " +
          d.seuil_anonymat + " postes)."));
        return;
      }
      var tete = el("div", "grille");
      var c1 = el("div", "carte");
      c1.appendChild(el("div", "chiffre", String(d.postes_actifs)));
      c1.appendChild(el("p", null, "postes actifs sur " + d.periode_jours + " jours"));
      tete.appendChild(c1);
      var c2 = el("div", "carte");
      c2.appendChild(el("div", "chiffre", Math.round(100 * d.mode_jeu_utilise / d.postes_actifs) + " %"));
      c2.appendChild(el("p", null, "utilisent le mode jeu"));
      tete.appendChild(c2);
      zone.appendChild(tete);

      var grille = el("div", "grille");
      grille.style.marginTop = "16px";
      SECTIONS.forEach(function (s) {
        if (d[s[0]] && Object.keys(d[s[0]]).length) {
          grille.appendChild(barres(s[1], d[s[0]], s[0] === "logiciels_jeu" ? d.postes_actifs : 0));
        }
      });
      zone.appendChild(grille);

      var plantages = d.plantages_7j || {};
      if (Object.keys(plantages).length) {
        zone.appendChild(el("h2", null, "Plantages sur 7 jours"));
        var t = el("table");
        var entete = el("tr");
        ["Composant", "Plantages", "Postes touchés"].forEach(function (h) { entete.appendChild(el("th", null, h)); });
        t.appendChild(entete);
        Object.keys(plantages).forEach(function (k) {
          var tr = el("tr");
          tr.appendChild(el("td", null, k));
          tr.appendChild(el("td", null, String(plantages[k].plantages)));
          tr.appendChild(el("td", null, Math.round(100 * plantages[k].postes / d.postes_actifs) + " %"));
          t.appendChild(tr);
        });
        var enveloppe = el("div", "tableau");
        enveloppe.appendChild(t);
        zone.appendChild(enveloppe);
      }
      zone.appendChild(el("p", null, "Mis à jour le " + d.genere_le +
        ". Les valeurs portées par moins de " + d.seuil_anonymat + " postes sont regroupées dans « autres »."));
    })
    .catch(function () {
      zone.textContent = "";
      zone.appendChild(el("p", "note", "Serveur de statistiques indisponible pour le moment."));
    });
})();
