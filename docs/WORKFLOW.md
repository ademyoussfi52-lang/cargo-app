# Workflow Git de l'équipe

```
main ──●────────●────────●─────── (toujours stable, CI verte)
        \      / \      /
 feat/trajets/carte   feat/demandes/accepter
```

## Chaque tâche
```powershell
.\scripts\sync.ps1                       # main à jour
git switch -c feat/trajets/carte         # 1 branche = 1 tâche
# ... coder avec Claude Code ...
git add -A; git commit -m "feat(trajets): ajouter la carte de sélection"
git push -u origin feat/trajets/carte    # push tout de suite (sauvegarde + visibilité)
```

## Terminer une tâche
```powershell
git fetch origin; git rebase origin/main  # récupérer le travail des autres
cd app; flutter analyze; flutter test; cd ..
npm --prefix functions run build
git push --force-with-lease               # seulement sur SA branche après rebase
gh pr create --fill --base main
```
Un autre membre relit et fait « Squash and merge ». Puis tout le monde lance `.\scripts\sync.ps1`.

## Préfixes de commit
`feat` nouvelle fonction · `fix` correction · `test` tests · `refactor` · `docs` · `chore` (config, deps) · `style` (UI pure)
Portée = module : `auth`, `profil`, `trajets`, `demandes`, `avis`, `core`, `functions`.

## Conflits
1. `git rebase origin/main` → résoudre les fichiers listés → `git add <fichier>` → `git rebase --continue`.
2. Si le conflit touche un fichier partagé (`lib/core`, `lib/models`, `pubspec.yaml`), en parler à l'équipe avant de choisir.
3. Demander à Claude Code : « aide-moi à résoudre ce conflit de rebase » (skill `git-workflow-and-versioning`).

## Ajouter une dépendance
Petite PR séparée `chore(deps): ajouter <paquet>` modifiant seulement `pubspec.yaml` / `pubspec.lock`, mergée vite, puis sync de tous.
