# HSM API Service Docker Image

This Docker image provides a test environment for communicating with the HSM API that uses SoftHSM (Software Hardware Security Module) in the background. Please note that this image is intended for development purposes only and should not be used in a production environment.

## Usage
To use this image, you can add it to your docker-compose.yml file as follows:

```yaml
hsm-api-service:
    image: ghcr.io/minvws/nl-rdo-hsm-api-service
    environment:
        USER_ID: '${USER_ID:-1000}'
        GROUP_ID: '${GROUP_ID:-1000}'
    volumes:
        - './secrets:/src/secrets'
    ports:
        - "8000:8000"
```

If you want to keep the softhsm tokens in a volume, so it is not removed when you remove the containers.

```yaml
hsm-api-service:
    volumes:
        - 'hsm-tokens:/var/lib/softhsm/tokens'
volumes:
  hsm-tokens:
```


### Explanation of the docker-compose.yml configuration:
- `environment`: This section allows you to set environment variables for the container. In this case, we provide two variables:
  - `USER_ID`: This variable determines the user ID inside the container. If not specified, it defaults to 1000.
  - `GROUP_ID`: This variable determines the group ID inside the container. If not specified, it defaults to 1000.
- `volumes`: This section maps the local ./secrets directory to the /src/secrets directory inside the container. The container creates the certificates and the pinfile in this directory.
- `ports`: This section maps port 8000 from the container to port 8000 on the host machine. You can modify the host port as needed.

## Notes

It is important to know that this Docker image is only intended for development purposes and should not be used in a production environment.

## Swagger

By default, there is swagger documentation available at /docs. When using the default port 8000. You can navigate to [https://localhost:8000/docs](https://localhost:8000/docs).

To talk to the HSM api you need a client certificate. To use the certificate in the browser you need to import the Client Certificate.

### Import Client Certificate

To use the client certificate in your browser, you need to convert the key and crt file to a pfx file.

You can do that by using the following command:

```shell
 openssl pkcs12 -export -out client-certificate.pfx -inkey secrets/pki/private/softhsm\^SoftHSMLabel\^\*\=create\,destroy\,use\,import.key -in secrets/pki/issued/softhsm\^SoftHSMLabel\^\*\=create\,destroy\,use\,import.crt
```

Now you can import the client-certificate.pfx file. For Windows, you can double-click on the file. Restart your browser and you can know select the certificate when you navigate to the documentation. 
