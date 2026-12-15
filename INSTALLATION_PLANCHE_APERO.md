# JS Dottignies – Planche apéro, 29 janvier 2027

Mise à jour du dépôt **existant** JSDOTTIGNIES/Saint-Nicolas, avec les mêmes identifiants, la même URL, les mêmes fonctions de paiement et la même base Supabase. L'archive est un **patch**, pas un dépôt complet : conservez tous les autres fichiers présents sur GitHub, particulièrement `assets/config.js`, `assets/logo-js-officiel.png`, les fonctions Supabase existantes et leurs secrets.

## 1. Clôturer Saint-Nicolas et sauvegarder

- Dans l'administration actuelle, fermer les réservations et exporter toutes les commandes (CSV). Vérifier que l'export est complet et conserver la sauvegarde dans un emplacement privé.
- Rapprocher les transactions Mollie et virements ; vérifier qu'aucun paiement encore en cours ni remboursement non traité ne sera perdu. Si nécessaire, terminer le rapprochement avant la suppression. Les transactions dans Mollie et la banque ne sont pas supprimées par ce script.
- Sauvegarder si possible la base Supabase (données de réservation, accès restreint). Le script efface définitivement les commandes de Saint-Nicolas. Il ne faut PAS le relancer après le changement d'événement.

## 2. Mettre à jour Supabase

Dans le projet existant (référence `zoxfytpebobmqzfjvbwy`), ouvrir **SQL Editor > New query**. Exécuter d'abord :

```sql
UPDATE public.event_settings SET booking_open=false WHERE id=1;
```

Puis copier/coller le contenu de `supabase/MISE_A_JOUR_PLANCHE_APERO_2027.sql` et cliquer Run. Le résultat attendu est deux produits actifs (1000 et 1800 centimes) et zéro réservation. Le script est transactionnel et refuse de s'exécuter si le titre ne contient pas Saint-Nicolas ou si les réservations sont ouvertes. Ne pas exécuter le schéma initial, ne pas recréer le projet, ne pas modifier les clés.

Les catégories techniques `enfant` et `adulte` sont réutilisées pour les formats 2 et 4 personnes, respectivement, sans changer le schéma existant. Elles ne sont plus affichées aux utilisateurs.

## 3. Remplacer les fichiers GitHub

Décompresser l'archive, ouvrir https://github.com/JSDOTTIGNIES/Saint-Nicolas en étant connecté au compte du club. Importer à la racine `index.html`, le dossier `assets` et éventuellement le dossier `supabase` (script SQL seulement), en conservant exactement l'arborescence. Ne pas supprimer le contenu existant du dépôt. Ne pas importer le ZIP lui-même. Ne pas remplacer `assets/config.js` ou le logo officiel. Commit sur `main`, vérifier la publication GitHub Pages et rafraîchir la page avec Ctrl+F5.

## 4. Vérifier les libellés de paiement et d'e-mail dans Supabase

Les fonctions actives ne sont pas accessibles en écriture ni en lecture via les comptes connectés à cette conversation. Pour conserver leur fonctionnement et leurs éventuelles modifications en production, elles ne sont pas remplacées par cette archive.

- Edge Functions > `create-checkout` : dans la version du code présente sur GitHub, le champ `description` de la requête Mollie contient `Saint-Nicolas JS Dottignies ${booking.reference}`. Dans **la version actuellement déployée**, remplacer uniquement ce libellé par `Planche apéro JS Dottignies ${booking.reference}` (si la fonction utilise un autre nom de variable, conserver cette variable). Ne changer ni le calcul du montant, ni les secrets, ni l'URL de retour, ni le webhook.
- Edge Functions > `confirm-transfer-email` : le code n'est pas présent dans le dépôt consulté. Vérifier et adapter uniquement le sujet, les textes et la date de l'événement (29 janvier 2027 dès 18h00). Conserver le fournisseur d'e-mail, les contrôles d'accès, les destinataires et les secrets.
- Examiner aussi les autres fonctions déployées qui envoient des e-mails (si présentes), ainsi que d'éventuelles tâches planifiées qui mentionnent Saint-Nicolas ou une ancienne date de virement.
- Ne pas redéployer les fonctions de paiement à partir d'une version ancienne. Les montants des planches sont lus dans `menus`, et validés par les fonctions existantes, selon le code source consulté.

## 5. Tests avant ouverture au public

- Se connecter à l'administration avec le compte actuel. Vérifier les compteurs à zéro et les deux produits. Régler la date limite de réservation souhaitée (non fournie dans l'affiche), puis ouvrir les réservations pendant le test contrôlé. Fermer à nouveau si un test échoue.
- Vérifier les totaux : 1 duo = 10 €, 1 grande = 18 €, 1 de chaque = 28 €, 2 duos + 3 grandes = 74 € pour 16 personnes.
- Tester Bancontact dans un environnement/mode Mollie de test adapté, vérifier le retour et le statut payé après webhook. Ne jamais présenter un paiement réel comme un test gratuit. Aucun paiement n'a été effectué par la création de cette archive.
- Tester la réservation par virement : statut attendu `transfer_pending`, montant et IBAN exacts, communication libre. Ne confirmer un virement qu'après réception réelle (ou utiliser un environnement de test). Vérifier la confirmation e-mail et son texte.
- Vérifier annulation, marquage d'un remboursement déjà effectué, export CSV, affichage smartphone. Les remboursements et l'annulation d'un paiement Mollie déjà lancé ne sont pas automatisés.
- Le formulaire est bloqué si la base n'a pas encore le titre exact `La planche apéro 2027` et des tarifs conformes. Les tarifs publics sont fixés à 10 € et 18 € ; pour changer ces tarifs ultérieurement, adapter aussi la page et la validation côté interface.
- Ne pas annoncer la réouverture avant ces contrôles. La date de réception des virements n'est pas inventée : les virements non payés restent à contrôler par le club.

## Limites de vérification

Le code du dépôt a été consulté en lecture seule. La syntaxe JavaScript et le contenu du ZIP ont été vérifiés localement. Le backend actif, les paiements, l'envoi d'e-mails, les droits RLS et la publication GitHub Pages n'ont pas pu être testés en conditions réelles. Les protections anti-abus et l'idempotence serveur signalées dans les instructions de sécurité du projet initial restent à vérifier. L'archive ne supprime aucune donnée par elle-même : seule l'exécution volontaire du SQL effectue la réinitialisation.
