# Politique de securite

## Ne jamais publier

- mots de passe PostgreSQL ;
- `N8N_ENCRYPTION_KEY` ;
- token du task runner ;
- credentials n8n, cookies, exports contenant des secrets ;
- sauvegardes ou fichiers `.env`.

Si un secret apparait dans Git, le supprimer de la derniere version ne suffit
pas : le revoquer immediatement, en generer un nouveau et verifier l'historique.

## Avant exposition Internet

- utiliser exclusivement HTTPS ;
- garder PostgreSQL et le broker sans port public ;
- creer un mot de passe unique pour le compte proprietaire n8n ;
- conserver la cle de chiffrement hors du serveur ;
- verifier les permissions Coolify et GitHub ;
- limiter les community nodes ;
- examiner chaque workflow importe avant activation ;
- sauvegarder et tester une restauration isolee.

## Signaler un probleme

Ne pas ouvrir d'issue publique contenant une preuve exploitable ou un secret.
Contacter d'abord le mainteneur via son profil GitHub avec un resume non sensible.

