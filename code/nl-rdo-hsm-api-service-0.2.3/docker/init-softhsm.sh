#!/bin/bash

# Check if SOFTHSM_LABEL environment variable is set
if [[ -z "$SOFTHSM_LABEL" ]]; then
    # Default value for SOFTHSM_LABEL if not set
    SOFTHSM_LABEL="SoftHSMLabel"
    echo "SOFTHSM_LABEL environment variable is not set. Using default value: $SOFTHSM_LABEL"
fi

# Check if SOFTHSM_PIN environment variable is set
if [[ -z "$SOFTHSM_PIN" ]]; then
    # Default value for $SOFTHSM_PIN if not set
    SOFTHSM_PIN=1234
    echo "SOFTHSM_PIN environment variable is not set. Using default value: $SOFTHSM_PIN"
fi

# Check if SOFTHSM_SO_PIN environment variable is set
if [[ -z "$SOFTHSM_SO_PIN" ]]; then
    # Default value for $SOFTHSM_SO_PIN if not set
    SOFTHSM_SO_PIN="so1234"
    echo "SOFTHSM_SO_PIN environment variable is not set. Using default value: $SOFTHSM_SO_PIN"
fi

# Check if output of `softhsm2-util --show-slots | grep "$SOFTHSM_LABEL"` exists
if softhsm2-util --show-slots | grep -q "$SOFTHSM_LABEL"; then
    echo "SoftHSM slot with label '$SOFTHSM_LABEL' exists."
    exit;
fi

echo "SoftHSM slot with label '$SOFTHSM_LABEL' does not exist. Initializing..."
softhsm2-util --init-token --slot 0 --label "$SOFTHSM_LABEL" --pin "$SOFTHSM_PIN" --so-pin "$SOFTHSM_SO_PIN"

su -c "echo $SOFTHSM_PIN > /src/secrets/someslot-000.pin" user

