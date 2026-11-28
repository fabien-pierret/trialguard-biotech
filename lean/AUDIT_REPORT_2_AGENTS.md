# Double Audit Indépendant (2 Agents `inherit`) — Lean 4 & Fidélité Mathématique (`TrialGuard`)

> **Date :** 27 novembre 2026  
> **Modèle utilisé pour les 2 sous-agents indépendants :** `inherit` (exclusivement)  
> **Cibles auditées :** `lean/TrialGuardCore.lean`, `lean/verify_lean.sh`, `docs/THEORY_TRIALGUARD.md`, `docs/ARXIV_PRIOR_ART_AUDIT.md`  
> **Résultat final post-corrections :** **100 % des remarques CRITIQUES, MODÉRÉES et MINEURES corrigées et re-vérifiées en sortie `0` (`-DwarningAsError=true` + inspection noyau `Lean.collectAxioms`).**

---

## 1. Agent 1 — Lean 4 Statement Auditor (Audit Hostile de Vacuité, Division par Zéro & Vérificateur)

| ID | Gravité | Constat initial de l'Agent 1 | Correction appliquée | Statut |
| :---: | :---: | :--- | :--- | :---: |
| **AUD-C1** | **CRITIQUE** | `verify_lean.sh` vulnérable au littéral char `'"'`, au spoofing stdout `#print` et aux commandes méta (`elab`/`macro`/`opaque`/`import`) | Lexer durci (char literals `'c'`, raw strings `r#*"..."#*`, blocage complet méta/import/non-axiom `#print`) + **inspection noyau native `Lean.collectAxioms` sur `.olean` compilé avec `-DwarningAsError=true`** + parsing ancré `re.fullmatch` | ✅ Résolu |
| **AUD-C2** | **CRITIQUE** | `decl_re` omettait `def`/`abbrev`/`instance`, identifiants Unicode/`«...»`, `nonrec`, attributs imbriqués `@[...]` et namespaces pointés | Éliminé à la racine par `KernelAudit.lean` qui itère directement sur **100 % des constantes** de `env.header.moduleData` dans le noyau Lean 4 (aucune regex ne peut être contournée) | ✅ Résolu |
| **AUD-M1** | **MODÉRÉ** | `manski_bounds_sharp` omettait `hM : 0 ≤ M` et ne prouvait pas que `0` et `M` appartiennent à `[0, M]` | Ajout de `(hM : (0 : Rat) ≤ M)` et preuve existentielle explicite `∃ yTm yCm ∈ [0, M], trueITTEffect = manskiLB/UB` | ✅ Résolu |
| **AUD-M2** | **MODÉRÉ** | Les 6 témoins dépliés par `simp` n'invoquaient pas mécaniquement les théorèmes conditionnels (sauf 1) | Section 5 portée à **8 témoins explicites** qui instancient et déchargent mécaniquement `frechet_boole_finite_space_sandwich`, `lp_violates_frechet_single_pillar4`, `lp_violates_frechet_arbitrary_K`, `hybridScore4_sandwich`, `manski_bounds_contain_true_itt`, `manski_bounds_sharp`, `manski_sign_reversal_iff`, `rosenbaum_critical_gamma_gt_one`, `rosenbaum_sign_reversal_iff`, `fwerUncorr_lower_bound`, `bonferroni_double_sum_fwer_control`, `faersPRR_ge_iff`, `clipped_additive_pillar_mono` | ✅ Résolu |
| **AUD-M3** | **MODÉRÉ** | `bonferroni_amendment_fwer_control` collapsait la somme interne en 1D et quantifiait `∀ t` au lieu de `t < T` | Remplacé par `bonferroni_double_sum_fwer_control` avec vraie **double somme 2D** `cumDoubleErrorSum` sur `errEp : Nat → Nat → Rat`, quantificateurs bornés `t < T, j < m t`, positivité `0 ≤ errEp`, et double conclusion `≤ α_0(1 - γ^T)` ET `< α_0` | ✅ Résolu |
| **AUD-M4** | **MODÉRÉ** | Quantificateurs globaux `∀ i : Nat` sur `lp_violates_frechet_arbitrary_K` et `noisyOrNat_frechet_boole_sandwich`, lien `maxNat` absent | Restreints aux quantificateurs bornés `∀ i < K` et `∀ i ≤ k` (`InUnitCubeK`) + lemme `maxNat_singlePillarAt` directement injecté dans `lp_violates_frechet_arbitrary_K` | ✅ Résolu |
| **AUD-M5** | **MODÉRÉ** | Libellé de la clause 2 de `clinical_gate_iff_minimax4` trop vague (« Zero Clean-Trial False Alarm ») | Renommé exactement en **Sub-Threshold Non-Escalation** avec distinction explicite vis-à-vis de `noisyOr4_zero_clean` | ✅ Résolu |
| **AUD-M6** | **MODÉRÉ** | `lp_uniform_blindness4` omettait `0 < tau` (exposants pairs + `tau < 0`) | Ajout de `(htau0 : (0 : Rat) < tau)` dans `lp_uniform_blindness4` et `lp_blindness_arbitrary_K` | ✅ Résolu |
| **AUD-m1..m4** | **MINEUR** | Hypothèses `faersPRR_*` trop strictes (`a>0,b>0,d>0`), `LEAN_BIN` figé, `-DwarningAsError=true` manquant, coquilles docstrings & `have` morts | Hypothèses relaxées (`a+b>0, c>0, d≥0` couvrant `a=0` et `b=0`), `LEAN_BIN` portable + `-DwarningAsError=true`, tous docstrings et `have` nettoyés | ✅ Résolu |

---

## 2. Agent 2 — Math Fidelity Referee (Standard *Biostatistics* / NeurIPS / ICML)

| ID | Gravité | Constat initial de l'Agent 2 | Correction appliquée | Statut |
| :---: | :---: | :--- | :--- | :---: |
| **REF-C1** | **CRITIQUE** | Théorème 1A (Fréchet–Boole probabiliste) non prouvé en Lean 4 | Ajout en Lean 4 de `frechet_boole_abstract_sandwich` (modèle abstrait sous-additif) ET `frechet_boole_finite_space_sandwich` (espace probabilisé fini pondéré concret `finiteProb` / `unionEvent`) | ✅ Résolu |
| **REF-C2** | **CRITIQUE** | Sur-revendication contre les architectures neuronales/MoE/LLM (`HINT`, `MMCTOP`, `MEXA-CTP`, `SAE-Audit`) opérant en espace latent/logit | Portée du Théorème 1D–1F strictement cantonnée aux agrégateurs en **espace de risques marginaux $r \in [0,1]^K$** (scorecards $L_p$, mélanges convexes) ; les architectures neuronales/LLM sont caractérisées précisément comme boîtes noires dépourvues de garantie algébrique structurelle Fréchet–minimax / Manski–Rosenbaum | ✅ Résolu |
| **REF-C3** | **CRITIQUE** | Décalage faible (`≥`) vs strict (`>`) et dimension ($K$ vs $K=4$) dans le Théorème 1C (`minimax4_unique_iff`) | Prose alignée sur l'axiome de dépassement strict (`r_i > τ → A(r) > τ`) + ajout en Lean 4 de `clinical_gate_iff_maxNat` et `maxNat_unique_iff` pour tout $K = k+1 \ge 1$ | ✅ Résolu |
| **REF-C4** | **CRITIQUE** | Confusion biostatistique entre sous-groupes *baseline* (multiplicité Pilier 1) et biais caché d'allocation Rosenbaum $\Gamma$ (bras unique / post-randomisation Pilier 2) | Dérivation complète en 3 lignes ajoutée pour le modèle populationnel $2\times 2$ de Rosenbaum ($\mathrm{OR}(p_T,p_C) \le \Gamma \iff p_{\mathrm{RB}}(p_T,\Gamma) \le p_C$) + affectation stricte : *baseline dredging* → Pilier 1 (Théorème 3) ; *external-control / single-arm / post-randomization collider bias* → Pilier 2 (Théorème 2E–2G) | ✅ Résolu |
| **REF-C5** | **CRITIQUE** | Désalignement de numérotation + 4 résultats prose absents en Lean (`lp_blindness_arbitrary_K`, `noisyOrNat_*`, double somme 2D, additivité pondérée + `hybridScore4`) | Les 4 familles ajoutées intégralement dans `TrialGuardCore.lean` (`58` théorèmes publics) + **table de correspondance bijective 1-pour-1** ajoutée dans `docs/THEORY_TRIALGUARD.md` | ✅ Résolu |
| **REF-M1..M6** | **MODÉRÉ** | « Strict containment » erroné, échelles *lower-is-better* (ADAS-Cog) & `[a,b]`, Haldane–Anscombe $+0.5$ FAERS + libellé `b`, erreurs Layer 2 (`Šidák`, `(d_T+d_C)/2`, `-Δ_LB/M`, signe `AVI_PHRED`), « orthogonal » vs dépendance positive, 12 références fondatrices + 4 auteurs arXiv + `SPOT` | 100 % corrigés dans `TrialGuardCore.lean` (`manskiLB_ab_shift_eq`, docstring `b`), `THEORY_TRIALGUARD.md` (normalisation $[a,b]$, Haldane–Anscombe $+0.5$, formules Layer 2 exactes, dépendance positive justifiant $H_\lambda$) et `ARXIV_PRIOR_ART_AUDIT.md` (tous auteurs arXiv, `SPOT`, et 12 références classiques ajoutées) | ✅ Résolu |
| **REF-m1..m4** | **MINEUR** | « Bernoulli–Weierstrass », « strict bounds », indexation $T \ge 0$, affichage $\times 100$ | 100 % harmonisés dans la prose et les docstrings Lean | ✅ Résolu |

---

## 3. Certification Finale (`lean/verify_lean.sh`)

- **Outil :** `Lean 4.36.0` (`-DwarningAsError=true`) + inspection noyau `Lean.collectAxioms`
- **Théorèmes publics vérifiés :** **58 / 58** (`0 sorry`, `0 admit`, `0` avertissement, `0` axiome custom, `0` `opaque`/`partial`/`unsafe`)
- **Axiomes noyau exclusifs :** `[propext, Classical.choice, Quot.sound]`
