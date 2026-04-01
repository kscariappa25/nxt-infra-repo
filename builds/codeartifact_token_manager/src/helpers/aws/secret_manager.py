import logging

from helpers.aws.core import ServiceCore

class SecretsManager(ServiceCore):
    def __init__(self, region: str = None) -> None:
        super().__init__('secretsmanager', region)

    def get_secret(self, secret_id: str) -> str:
        try:
            response = self.service_client.get_secret_value(
                SecretId=secret_id
            )
            return response.get('SecretString', '')
        except Exception as ex:
            logging.error(f'Unable to retrive secret value for key: '
                         f'{secret_id}. error: {ex}')
            return None

    def create_secret(
            self,
            secret_name: str,
            secret_string: str,
            secret_description: str = ''
        ):
        try:
            response = self.service_client.create_secret(
                Name=secret_name,
                Description=secret_description,
                SecretString=secret_string,
                Tags=[
                    {
                        'Key': 'application',
                        'Value': 'ngem-ops'
                    },
                ]
            )
            return response.get('SecretString', '')
        except Exception as ex:
            logging.error(f'Unable to create secret value for key: '
                         f'{secret_name}. error: {ex}')
            raise ex

    def put_secret(
            self,
            secret_name: str,
            secret_string: str
        ):
        try:
            response = self.service_client.put_secret_value(
                SecretId=secret_name,
                SecretString=secret_string
            )
            return response.get('SecretString', '')
        except Exception as ex:
            logging.error(f'Unable to save secret value for key: '
                         f'{secret_name}. error: {ex}')
            raise ex
