#!/bin/bash

export EASYRSA_BATCH="yes"

cd /src

if [[ ! -d secrets/pki ]]; then
    echo "Init PKI"
    easyrsa init-pki
fi

if [[ ! -f secrets/pki/ca.crt ]]; then
    echo "Build CA"
    export EASYRSA_REQ_CN="softHSMdemo"
    easyrsa build-ca nopass
    unset EASYRSA_REQ_CN
fi

if [[ ! -f secrets/pki/private/hsmservice.key ]]; then
    echo "Build hsmservice"
    easyrsa build-server-full hsmservice nopass
fi

if [[ ! -f "secrets/pki/private/softhsm^SoftHSMLabel^*=create,destroy,use,import.key" ]]; then
    echo "Build softhsm everything allowed certificate"
    easyrsa build-client-full 'softhsm^SoftHSMLabel^*=create,destroy,use,import' nopass
fi

if [[ ! -f "secrets/pki/private/softhsm^SoftHSMLabel^RSA*=use.key" ]]; then
    echo "Build softhsm RSA use certificate"
    easyrsa build-client-full 'softhsm^SoftHSMLabel^RSA*=use' nopass
fi

if [[ ! -f "secrets/pki/private/softhsm^SoftHSMLabel^EC*=use.key" ]]; then
    echo "Build softhsm EC use certificate"
    easyrsa build-client-full 'softhsm^SoftHSMLabel^EC*=use' nopass
fi

echo "Build crl"
easyrsa gen-crl
