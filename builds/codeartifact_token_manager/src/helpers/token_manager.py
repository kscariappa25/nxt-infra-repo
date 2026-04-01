import os
import sys
from datetime import datetime, timedelta

SRC_DIR = os.path.abspath(os.path.dirname(__file__))
ROOT_DIR = os.path.dirname(SRC_DIR)
HELPERS_DIR = os.path.join(SRC_DIR, 'helpers')

sys.path.extend([SRC_DIR, ROOT_DIR, HELPERS_DIR])

from helpers.aws.codeartifact import CodeArtifact
from helpers.aws.secret_manager import SecretsManager
from helpers.config_manager import ConfigManager
from config import (
    logging,
    CODEARTIFACT_ACCOUNT_ID_KEY,
    CODEARTIFACT_DOMAIN_KEY,
    CODEARTIFACT_REPO_NAME_KEY,
    CODEARTIFACT_ROLE_NAME_KEY,
    CODEARTIFACT_AUTH_TOKEN_SECRET_ID,
    CODEARTIFACT_REPOSITORY_REGION,
    CODEARTIFACT_AUTH_TOKEN_DURATION_SECONDS,
    CODEARTIFACT_AUTH_TOKEN_EXPIRATION_TIMESTAMP_FORMAT,
    SPECIFIC_PACKAGES
)


def duration_datetime_to_timestamp(duration_timestamp: datetime):
    return datetime.strftime(
        duration_timestamp,
        CODEARTIFACT_AUTH_TOKEN_EXPIRATION_TIMESTAMP_FORMAT
    )


def duration_timestamp_to_datetime(duration_timestamp: str):
    return datetime.strptime(
        duration_timestamp,
        CODEARTIFACT_AUTH_TOKEN_EXPIRATION_TIMESTAMP_FORMAT
    )


class TokenManager:
    def __init__(self):
        self._config = None
        self._codeartifact_account_id = None
        self._codeartifact_domain = None
        self._codeartifact_role_name = None
        self._codeartifact_repository = None
        self._codeartifact_token_secret_id = CODEARTIFACT_AUTH_TOKEN_SECRET_ID
        self._codeartifact_repository_region = CODEARTIFACT_REPOSITORY_REGION
        self._duration_seconds = CODEARTIFACT_AUTH_TOKEN_DURATION_SECONDS
        self._codeartifact_manager = None

    @property
    def codeartifact_manager(self):
        if self._codeartifact_manager:
            return self._codeartifact_manager
        self._codeartifact_manager = CodeArtifact(
            region=self._codeartifact_repository_region,
            assume_role_account_id=self.codeartifact_account_id,
            assume_role_name=self.codeartifact_role_name
        )
        return self._codeartifact_manager

    @property
    def _config_manager(self):
        if self._config:
            return self._config
        self._config = ConfigManager()
        return self._config

    @property
    def codeartifact_account_id(self):
        if self._codeartifact_account_id:
            return self._codeartifact_account_id
        self._codeartifact_account_id = self._config_manager.get_config(
            CODEARTIFACT_ACCOUNT_ID_KEY
        )
        return self._codeartifact_account_id

    @property
    def codeartifact_domain(self):
        if self._codeartifact_domain:
            return self._codeartifact_domain
        self._codeartifact_domain = self._config_manager.get_config(
            CODEARTIFACT_DOMAIN_KEY
        )
        return self._codeartifact_domain

    @property
    def codeartifact_repository(self):
        if self._codeartifact_repository:
            return self._codeartifact_repository
        self._codeartifact_repository = self._config_manager.get_config(
            CODEARTIFACT_REPO_NAME_KEY
        )
        return self._codeartifact_repository

    @property
    def codeartifact_role_name(self):
        if self._codeartifact_role_name:
            return self._codeartifact_role_name
        self._codeartifact_role_name = self._config_manager.get_config(
            CODEARTIFACT_ROLE_NAME_KEY
        )
        return self._codeartifact_role_name

    def _save_auth_token(self, auth_token: str):
        secret_manager = SecretsManager()
        secret_value = secret_manager.get_secret(
            secret_id=self._codeartifact_token_secret_id
        )
        if not secret_value:
            secret_manager.create_secret(
                secret_name=self._codeartifact_token_secret_id,
                secret_string=auth_token
            )
            return
        secret_manager.put_secret(
            secret_name=self._codeartifact_token_secret_id,
            secret_string=auth_token
        )

    def _get_auth_token(self):
        auth_token = self.codeartifact_manager.get_auth_token(
            self.codeartifact_domain,
            self.codeartifact_account_id,
            duration_seconds=self._duration_seconds
        )
        return auth_token

    def check_and_refresh_codeartifact_auth_token(self):
        logging.info('Fetching code artifact auth token')
        auth_token = self._get_auth_token()
        logging.info('Saving code artifact auth token')
        self._save_auth_token(auth_token)

    def list_packages(self):
        packages = self.codeartifact_manager.list_packages(
            self.codeartifact_domain,
            self.codeartifact_account_id,
            repository=self.codeartifact_repository
        )
        if not packages:
            logging.info("No packages found..")
        logging.info(f"Packages: {packages}")
        return packages or []
