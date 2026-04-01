import logging
from typing import List

from helpers.aws.core import ServiceCore
from config import DEFAULT_REGION


class SES(ServiceCore):
    def __init__(self, region: str = DEFAULT_REGION) -> None:
        super().__init__('ses', region)

    def get_template(self, template_name: str) -> dict:
        try:
            response = self.service_client.get_template(TemplateName=template_name)
            return response.get('Template', {})
        except self.service_client.exceptions.TemplateDoesNotExistException:
            logging.error(f'Template: {template_name} does not exist.')
            return {}
        except Exception as ex:
            logging.error(f'Unable to create template: {template_name}. error: {ex}')
            raise ex

    def send_email(
            self,
            from_address: str,
            to_addresses: List[str],
            subject_part: str,
            html_part: str,
            cc_addresses: List[str] = None,
            bcc_addresses: List[str] = None,
        ) -> list:
        try:
            kwargs = {'Destination': {}}
            kwargs['Destination']['ToAddresses'] = to_addresses
            if cc_addresses:
                kwargs['Destination']['CcAddresses'] = cc_addresses
            if bcc_addresses:
                kwargs['Destination']['BccAddresses'] = bcc_addresses
            response = self.service_client.send_email(
                Source=from_address,
                Message={
                    'Subject': {'Charset': 'UTF-8', 'Data': subject_part},
                    'Body': {'Html': {'Charset': 'UTF-8', 'Data': html_part}}
                },
                **kwargs
            )
            return response
        except Exception as ex:
            logging.error(f'Unable to send email. error: {ex}')
            raise ex
