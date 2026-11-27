#!/bin/bash


SERVICE="nginx"
URL_TEST="http://localhost"
LOG_FILE="/var/log/surveillance-nginx.log"
ADMIN_EMAIL="administrateur@domaine.local"
NOM_SERVEUR=$(hostname)

INTERVALLE=5
DELAI_CONFIRMATION=2
MAX_TENTATIVES=3

COMPTEUR_ECHECS=0
ALERTE_CRITIQUE_ENVOYEE=0
CODE_HTTP="000"

journaliser() {
    local niveau="$1"
    local message="$2"
    local horodatage
    horodatage=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$horodatage] [$niveau] $message" | tee -a "$LOG_FILE"
}

notifier_admin() {
    local sujet="$1"
    local corps="$2"
    local horodatage
    horodatage=$(date "+%Y-%m-%d %H:%M:%S")

    if command -v mail >/dev/null 2>&1; then
        {
            echo "Serveur   : $NOM_SERVEUR"
            echo "Service   : $SERVICE"
            echo "Date/Heure: $horodatage"
            echo "----------------------------------------"
            echo "$corps"
        } | mail -s "[$NOM_SERVEUR] $sujet" "$ADMIN_EMAIL"
    else
        journaliser "AVERTISSEMENT" "Utilitaire 'mail' absent : notification non envoyée ($sujet)."
    fi
}

verifier_service() {
    if ! systemctl is-active --quiet "$SERVICE"; then
        CODE_HTTP="000"
        return 1
    fi

    CODE_HTTP=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "$URL_TEST")
    if [[ "$CODE_HTTP" != "200" && "$CODE_HTTP" != "301" && "$CODE_HTTP" != "302" ]]; then
        return 2
    fi

    return 0
}


journaliser "INFO" "Démarrage du mécanisme de surveillance pour le service $SERVICE."

while true; do
    verifier_service
    ETAT=$?

    if [ $ETAT -eq 0 ]; then
        journaliser "OK" "Service $SERVICE opérationnel (Code HTTP : $CODE_HTTP)."
        COMPTEUR_ECHECS=0
        ALERTE_CRITIQUE_ENVOYEE=0
    else
        journaliser "AVERTISSEMENT" "Anomalie détectée (Code retour : $ETAT, HTTP : $CODE_HTTP). Confirmation dans ${DELAI_CONFIRMATION}s..."
        sleep "$DELAI_CONFIRMATION"

        verifier_service
        ETAT_CONFIRME=$?

        if [ $ETAT_CONFIRME -ne 0 ]; then
            if [ $COMPTEUR_ECHECS -lt $MAX_TENTATIVES ]; then
                ((COMPTEUR_ECHECS++))
                journaliser "ALERTE" "Indisponibilité confirmée. Tentative de relance $COMPTEUR_ECHECS/$MAX_TENTATIVES..."

                sudo /bin/systemctl restart "$SERVICE"
                sleep 2

                verifier_service
                if [ $? -eq 0 ]; then
                    journaliser "SUCCÈS" "Le service $SERVICE a été relancé avec succès (Code HTTP : $CODE_HTTP)."
                    notifier_admin "Rétablissement automatique de Nginx" \
                        "Une indisponibilité du service $SERVICE a été détectée et corrigée automatiquement après $COMPTEUR_ECHECS tentative(s)."
                    COMPTEUR_ECHECS=0
                    ALERTE_CRITIQUE_ENVOYEE=0
                else
                    journaliser "ÉCHEC" "La tentative de relance n°$COMPTEUR_ECHECS a échoué."
                    notifier_admin "Échec de relance de Nginx (Tentative $COMPTEUR_ECHECS/$MAX_TENTATIVES)" \
                        "La tentative de redémarrage n°$COMPTEUR_ECHECS du service $SERVICE n'a pas permis de rétablir le service."
                fi
            else
                journaliser "CRITIQUE" "Seuil maximal de relances atteint ($MAX_TENTATIVES). Intervention humaine requise."
                if [ $ALERTE_CRITIQUE_ENVOYEE -eq 0 ]; then
                    notifier_admin "CRITIQUE : Arrêt définitif de Nginx" \
                        "Le service $SERVICE reste indisponible après $MAX_TENTATIVES tentatives de relance. Une intervention manuelle de l'administrateur est requise."
                    ALERTE_CRITIQUE_ENVOYEE=1
                fi
            fi
        else
            journaliser "INFO" "Fausse alerte écartée : le service $SERVICE répond de nouveau normalement."
        fi
    fi

    sleep "$INTERVALLE"
done

