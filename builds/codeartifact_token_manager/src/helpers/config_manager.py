from helpers.aws.ssm import ParameterStoreReader


class ConfigManager:
    def __init__(self) -> None:
        self.region = 'us-east-1'
        self._param_store_reader = None

    @property
    def param_store_reader(self):
        if self._param_store_reader:
            return self._param_store_reader
        self._param_store_reader = ParameterStoreReader(region=self.region)
        return self._param_store_reader

    def get_config(self, key: str) -> str:
        return self.param_store_reader.get_key_value(key)
