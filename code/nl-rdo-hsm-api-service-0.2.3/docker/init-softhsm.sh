#!/bin/bash

if [[ -z "$SOFTHSM_LABEL" ]]; then
    SOFTHSM_LABEL="SoftHSMLabel"
    echo "SOFTHSM_LABEL environment variable is not set. Using default value: $SOFTHSM_LABEL"
fi

if [[ -z "$SOFTHSM_PIN" ]]; then
    SOFTHSM_PIN=1234
    echo "SOFTHSM_PIN environment variable is not set. Using default value: $SOFTHSM_PIN"
fi

if [[ -z "$SOFTHSM_SO_PIN" ]]; then
    SOFTHSM_SO_PIN="so1234"
    echo "SOFTHSM_SO_PIN environment variable is not set. Using default value: $SOFTHSM_SO_PIN"
fi

if softhsm2-util --show-slots | grep -q "$SOFTHSM_LABEL"; then
    echo "SoftHSM slot with label '$SOFTHSM_LABEL' exists."
else
    echo "SoftHSM slot with label '$SOFTHSM_LABEL' does not exist. Initializing..."
    softhsm2-util --init-token --slot 0 --label "$SOFTHSM_LABEL" --pin "$SOFTHSM_PIN" --so-pin "$SOFTHSM_SO_PIN"
fi

if [ ! -f /src/secrets/someslot-000.pin ]; then
    echo "Creating pin file..."
    su -c "echo $SOFTHSM_PIN > /src/secrets/someslot-000.pin" hsmuser
fi

