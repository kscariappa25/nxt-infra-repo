import logging

from helpers.aws.core import ServiceCore

class CodeArtifact(ServiceCore):
    def __init__(
            self,
            region: str = None,
            assume_role_account_id: str = None,
            assume_role_name: str = None) -> None:
        super().__init__('codeartifact', region)
        self._assume_role_account_id = assume_role_account_id
        self._assume_role_name = assume_role_name
        self._assumed_service_client = None

    @property
    def assumed_service_client(self):
        if self._assumed_service_client:
            return self._assumed_service_client
        self._assumed_service_client = self.get_service_client(
            self._assume_role_account_id,
            self._assume_role_name
        )
        return self._assumed_service_client

    def get_auth_token(
            self,
            domain: str,
            domain_owner: str,
            duration_seconds: int = 900
        ) -> str:
        try:
            response = self.assumed_service_client.get_authorization_token(
                domain=domain,
                domainOwner=domain_owner,
                durationSeconds=duration_seconds
            )
            return response.get('authorizationToken', '')
        except Exception as ex:
            logging.error(f'Unable to retrive auth token. error: {ex}')
            raise ex

    def list_packages(
            self,
            domain: str,
            domain_owner: str,
            repository: str
        ) -> list:
        try:
            all_packages = []
            response = self.assumed_service_client.list_packages(
                domain=domain,
                domainOwner=domain_owner,
                repository=repository
            )
            if not response.get('packages', []):
                return []
            all_packages.extend(response['packages'])
            while response.get('nextToken'):
                response = self.assumed_service_client.list_packages(
                    domain=domain,
                    domainOwner=domain_owner,
                    repository=repository,
                    nextToken=response['nextToken']
                )
                all_packages.extend(response['packages'])
            return all_packages
        except Exception as ex:
            logging.error(f'Unable to retrive packages. error: {ex}')
            raise ex
