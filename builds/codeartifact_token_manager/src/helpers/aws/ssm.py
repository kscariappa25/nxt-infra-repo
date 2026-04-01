from helpers.aws.core import ServiceCore


class ParameterStoreReader(ServiceCore):
    def __init__(self, region=None) -> None:
        super().__init__('ssm', str(region))

    def get_key_value(self, key: str, is_encrypted: bool = False) -> str:
        if '//' in key:
            param_value = self.service_client.get_parameter_by_path(
                Path=key,
                WithDecryption=is_encrypted
            )
            return param_value
        param_value = self.service_client.get_parameter(
            Name=key,
            WithDecryption=is_encrypted
        )
        return param_value.get('Parameter', {}).get('Value', '')
