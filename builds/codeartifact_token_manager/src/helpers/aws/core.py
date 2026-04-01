import boto3


class ServiceCore:
    def __init__(
            self,
            service_name: str,
            region: str
        ) -> None:
        self.region = region
        self.service_name = service_name
        self._service_session = None
        self._service_client = None

    @property
    def service_session(self):
        if self._service_session:
            return self._service_session
        self._service_session = boto3.Session(region_name=self.region)
        return self._service_session

    @property
    def service_client(self):
        if self._service_client:
            return self._service_client
        self._service_client = self.service_session.client(self.service_name)
        return self._service_client

    def get_assumed_role_credentials(
            self, assume_role_arn: str,
            assume_role_session_name: str
        ):
        sts_client = self.service_session.client('sts')
        tmp_credentials = sts_client.assume_role(
            RoleArn=assume_role_arn,
            RoleSessionName=assume_role_session_name
        )
        return tmp_credentials.get('Credentials')

    def get_service_client(
            self, assume_role_account_id: str, assume_role_name: str
        ):
        if not assume_role_name:
            return self.service_client
        assume_role_arn = f'arn:aws:iam::{assume_role_account_id}:role'\
                        f'/{assume_role_name}'
        assume_role_session_name = f'{assume_role_name}-session'
        tmp_credentials = self.get_assumed_role_credentials(
            assume_role_arn, assume_role_session_name
        )
        tmp_client = self.service_session.client(
            self.service_name,
            aws_access_key_id=tmp_credentials.get('AccessKeyId'),
            aws_secret_access_key=tmp_credentials.get('SecretAccessKey'),
            aws_session_token=tmp_credentials.get('SessionToken'),
            region_name=self.region
        )
        return tmp_client
