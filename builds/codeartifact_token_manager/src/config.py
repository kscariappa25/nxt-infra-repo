import os
import logging

APP_NAME = 'code-artifact-token-manager'
logging.getLogger().setLevel(logging.INFO)

DEFAULT_REGION = os.environ.get('SERVICE_REGION', 'us-east-1')

# constants
CODEARTIFACT_ACCOUNT_ID_KEY = 'CODEARTIFACT_ACCOUNT_ID'
CODEARTIFACT_DOMAIN_KEY = 'NUGET_DOMAIN_NAME'
CODEARTIFACT_REPO_NAME_KEY = 'NUGET_REPO_NAME'
CODEARTIFACT_ROLE_NAME_KEY = 'CODEARTIFACT_ROLE_NAME'
CODEARTIFACT_AUTH_TOKEN_SECRET_KEY = os.environ.get(
    'CODEARTIFACT_AUTH_TOKEN_SECRET_KEY',
    '/nextgen/ngem-ops/aws-codeartifact-nuget-repository'
)
CODEARTIFACT_AUTH_TOKEN_SECRET_ID = os.environ.get(
    'CODEARTIFACT_AUTH_TOKEN_SECRET_ID',
    'nuget-code-artifact-token-auth-token'
)
CODEARTIFACT_AUTH_TOKEN_EXPIRATION_TIMESTAMP_FORMAT = '%d-%b-%Y-%H:%M:%S'
CODEARTIFACT_AUTH_TOKEN_DURATION_SECONDS = int(os.environ.get(
    'CODEARTIFACT_AUTH_TOKEN_DURATION_SECONDS',
    str(12 * 3600)
))
CODEARTIFACT_REPOSITORY_REGION = os.environ.get(
    'CODEARTIFACT_REPOSITORY_REGION',
    'us-east-2'
)
SPECIFIC_PACKAGES = str.split(',', os.environ.get('SPECIFIC_PACKAGES', ','))
