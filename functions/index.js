const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.paygateWebhook = functions.https.onRequest(async (req, res) => {
    try {
        // Vérifier méthode POST
        if (req.method !== "POST") {
            return res.status(405).send("Méthode non autorisée");
        }

        const data = req.body;
        const { identifier, status, amount } = data;

        // Vérification minimale
        if (!identifier || !status) {
            return res.status(400).send("Données invalides");
        }

        // Vérifier que status = succès ("0" pour PayGate)
        if (status !== "0") {
            return res.status(400).send("Paiement non validé");
        }

        // Vérifier le format identifier (format attendu: M228_UID_TIMESTAMP)
        const parts = identifier.split('_');
        if (parts.length < 3) {
            return res.status(400).send("Identifier invalide");
        }

        const uid = parts[1];

        // Vérifier montant (2000 FCFA par exemple)
        const expectedAmount = 2000;
        if (parseInt(amount) !== expectedAmount) {
            return res.status(400).send("Montant incorrect");
        }

        const userRef = admin.database().ref(`users/${uid}`);
        const snapshot = await userRef.once('value');

        // Note: On peut créer l'utilisateur s'il n'existe pas ou simplement vérifier
        if (!snapshot.exists()) {
            // Optionnel: créer le nœud si c'est un premier paiement
            await userRef.set({ email: "artiste@monitoring228.app" });
        }

        const userData = snapshot.val() || {};

        // Éviter double traitement
        if (userData.lastPaymentId === identifier) {
            return res.status(200).send("Déjà traité");
        }

        // Mise à jour du statut PRO
        await userRef.update({
            isPro: true,
            proSince: admin.database.ServerValue.TIMESTAMP,
            lastPaymentId: identifier
        });

        return res.status(200).send("OK");

    } catch (error) {
        console.error("Erreur webhook:", error);
        return res.status(500).send("Erreur serveur");
    }
});
