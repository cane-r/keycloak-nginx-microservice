# A project that uses keycloak as IAM and two spring boot microservices and nginx/openresty api gateway and simple react ui for registering new users on Keycloak IAM (ananymous access)

## How to use
* ``/caller/`` for seeing logged in users oauth2 properties , and docker host os and vm name ( caller service calls callee service)
* ``/caller2/`` for simulating unauthenticated access ( caller service calls callee service)
* ``/public/hello`` for accessing public ananymous access
* ``paths under other than /public are protected by default and will redirect you to keyloak if not logged in`` 

## How to build and run
* Install & Run : ``docker-compose -f docker-compose/keycloak.yml up --build --scale caller=1 --scale callee=1 `` 
* Adjust --scale parameters to spin up multiple downstream services 