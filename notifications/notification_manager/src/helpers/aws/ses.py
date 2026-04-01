import logging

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

    def create_template(self, template_name: str, subject_part: str, html_part: str) -> list:
        try:
            response = self.service_client.create_template(
                Template={
                    'TemplateName': template_name,
                    'SubjectPart': subject_part,
                    'HtmlPart': html_part
                }
            )
            return response
        except Exception as ex:
            logging.error(f'Unable to create template: {template_name}. error: {ex}')
            raise ex

    def update_template(self, template_name: str, subject_part: str, html_part: str) -> list:
        try:
            response = self.service_client.update_template(
                Template={
                    'TemplateName': template_name,
                    'SubjectPart': subject_part,
                    'HtmlPart': html_part
                }
            )
            return response
        except Exception as ex:
            logging.error(f'Unable to update template: {template_name}. error: {ex}')
            raise ex
