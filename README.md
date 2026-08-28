# Az-N8N

[![Validate starter](https://github.com/propann/Az-N8N/actions/workflows/ci.yml/badge.svg)](https://github.com/propann/Az-N8N/actions/workflows/ci.yml)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)
[![n8n 2.36.8](https://img.shields.io/badge/n8n-2.36.8-ff6d5a.svg)](https://github.com/n8n-io/n8n/releases/tag/n8n%402.36.8)

Starter **n8n auto-heberge** pour Docker Compose et Coolify, avec PostgreSQL,
task runners externes, sauvegardes manuelles, CI et workflows d'exemple sans
identifiants.

> Etat reel : la configuration a ete controlee statiquement, mais n'a pas
> encore ete demarree sur une instance Coolify depuis ce depot. Le premier
> deploiement reel doit donc etre valide avant d'annoncer une mise en production.

## Ce que contient le depot

- n8n `2.36.8`, version stable au 28 aout 2026 ;
- PostgreSQL 16 avec volume persistant et healthcheck ;
- volume n8n persistant pour les reglages et donnees binaires ;
- task runner externe separe pour les noeuds Code JavaScript/Python ;
- aucune base de donnees ni port d'administration exposes publiquement ;
- variables critiques obligatoires avant le deploiement ;
- retention automatique des anciennes executions ;
- script de generation de secrets et script de sauvegarde ;
- workflows d'exemple inactifs, sans credential ;
- controle CI de Compose, des scripts et des JSON.

## Architecture

```text
Internet
   |
Coolify / Traefik / HTTPS
   |
 n8n :5678 ---- PostgreSQL :5432
   |
 task broker :5679 ---- n8n-runner
```

Coolify cree lui-meme le reseau prive de la stack. Le fichier Compose ne cree
donc volontairement aucun reseau personnalise et ne publie aucun `ports:`.

## Deploiement Coolify

### 1. Creer la ressource

Dans Coolify :

1. ouvrir le projet et l'environnement cibles ;
2. choisir **New Resource**, puis **Public Repository** ;
3. utiliser `https://github.com/propann/Az-N8N` ;
4. choisir le build pack **Docker Compose** ;
5. utiliser la branche `main`, le dossier de base `/` et le fichier
   `/compose.yaml`.

### 2. Creer les secrets

Sur une machine avec OpenSSL :

```bash
bash scripts/generate-secrets.sh
```

Copier les valeurs obtenues dans les variables d'environnement de Coolify.
Ne jamais les placer dans Git, une capture d'ecran ou un ticket public.

Variables indispensables :

```dotenv
POSTGRES_PASSWORD=<secret genere>
N8N_ENCRYPTION_KEY=<secret genere et conserve hors du serveur>
N8N_RUNNERS_AUTH_TOKEN=<secret genere>
N8N_HOST=n8n.example.com
N8N_EDITOR_BASE_URL=https://n8n.example.com
WEBHOOK_URL=https://n8n.example.com
```

`N8N_HOST` contient uniquement le nom d'hote. Les deux URL contiennent le
protocole HTTPS et ne se terminent pas par `/`.

### 3. Regler le domaine

Dans le service `n8n`, definir le domaine HTTPS sur le port interne `5678`.
PostgreSQL, le broker `5679` et le runner restent internes a la stack.

### 4. Deployer et verifier

Apres le deploiement :

```bash
curl -fsS https://n8n.example.com/healthz
```

Puis :

1. creer le premier compte proprietaire dans l'interface n8n ;
2. verifier que `postgres`, `n8n` et `n8n-runner` restent stables dans les logs ;
3. importer manuellement les JSON de `examples/workflows/` ;
4. executer les exemples avant de les activer ;
5. tester un webhook avec une URL de test, puis une URL de production.

## Utilisation locale

```bash
cp .env.example .env
bash scripts/generate-secrets.sh
# Reporter les trois secrets dans .env, puis adapter le domaine.
docker compose up -d
docker compose ps
docker compose logs --tail=100 n8n n8n-runner postgres
```

Le mode local en HTTP exige d'adapter `N8N_PROTOCOL`, les URL publiques et
`N8N_SECURE_COOKIE`. La configuration par defaut vise Coolify en HTTPS.

## Sauvegarde

Depuis un clone du depot utilise par Docker Compose :

```bash
bash scripts/backup.sh
```

Le script cree dans `backups/` :

- un dump PostgreSQL compresse ;
- une archive du volume `/home/node/.n8n` ;
- un fichier SHA-256 lorsque `sha256sum` est disponible.

La sauvegarde n'est recuperable que si la valeur exacte de
`N8N_ENCRYPTION_KEY` est aussi conservee dans un coffre separe. Le script ne
copie volontairement jamais ce secret.

Avant toute restauration : arreter les executions, conserver une seconde copie
des volumes, verifier les archives et tester la restauration sur une stack
isolee. Ne jamais executer `docker compose down -v` sur la production.

## Mise a jour et retour arriere

1. lire les notes de version n8n et les changements incompatibles ;
2. creer une sauvegarde ;
3. modifier `N8N_VERSION` vers une version stable precise ;
4. redeployer ;
5. verifier `/healthz`, les logs, un workflow manuel et un webhook ;
6. en cas d'echec, remettre l'image precedente et restaurer la base seulement
   si une migration l'exige.

Eviter le tag `latest` : un redeploiement ne doit pas changer de version sans
decision explicite.

## Securite

- HTTPS obligatoire en production ;
- base de donnees non exposee ;
- cle de chiffrement explicite et stable ;
- acces aux variables d'environnement bloque dans les noeuds Code ;
- community packages desactives par defaut ;
- telemetrie et personnalisation desactivees ;
- suppression automatique des anciennes executions activee ;
- aucun credential dans les exemples ou le depot.

Voir [SECURITY.md](SECURITY.md) avant d'exposer l'instance a Internet.

## Limites connues

- une seule instance principale n8n ;
- pas de Redis ni de queue mode ;
- pas de haute disponibilite ;
- les fichiers binaires utilisent le volume local, adapte a une petite instance ;
- les sauvegardes ne sont ni planifiees ni envoyees hors machine ;
- les API et services externes doivent etre configures par l'utilisateur ;
- aucun workflow n'est presente comme operationnel avant un test avec ses vrais comptes.

Pour augmenter la charge, il faudra concevoir une autre architecture avec
Redis, workers et stockage binaire partage. Ajouter seulement des replicas a
cette stack casserait les executions : ce n'est pas une option cachee.

## Licence

Les fichiers propres a **Az-N8N** sont sous licence MIT. n8n est distribue
separement sous sa licence source-available Sustainable Use License ; la licence
MIT de ce depot ne remplace pas celle de n8n.
