import os

from jinja2 import Environment, BaseLoader

from helpers.aws.ses import SES
from config import (
    logging,
    DEFAULT_REGION,
    BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME,
    BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME,
    SES_FROM_EMAIL_ADDRESS_PARAMETER_KEY
)
from helpers.config_manager import ConfigManager


class EmailManager:
    def __init__(self, region: str = DEFAULT_REGION):
        self._ses = None
        self._region = region
        self._config_manager = None

    @property
    def config_manager(self):
        if self._config_manager:
            return self._config_manager
        self._config_manager = ConfigManager()
        return self._config_manager

    @property
    def ses(self):
        if self._ses:
            return self._ses
        self._ses = SES(region=self._region)
        return self._ses

    def render_template(self, template, metadata):
        render_template = Environment(loader=BaseLoader()).from_string(template)
        rendered_template = render_template.render(**metadata)
        return rendered_template

    def _get_template_name_from_metadata(self, email_body_metadata: dict):
        state = email_body_metadata['detail']['state']
        if state == 'SUCCESS':
            return BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME
        if state == 'FAILED':
            return BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME
        raise Exception(f'Invalid event state: {state}')

    def _get_template_from_ses(self, email_metadata: dict):
        ses_template_name = self._get_template_name_from_metadata(email_metadata)
        tmp_ses_template = self.ses.get_template(ses_template_name)
        if not tmp_ses_template:
            raise Exception(f'Template: {ses_template_name} does not exist.')
        return tmp_ses_template

    def _render_subject(self, subject_template: str, email_subject_metadata: dict):
        subject_metadata = {"project_name": email_subject_metadata["detail"]["pipeline"]}
        rendered_template = self.render_template(subject_template, subject_metadata)
        return rendered_template

    def _render_body(self, body_template: str, email_body_metadata: dict):
        body_metadata = {"project_name": email_body_metadata["detail"]["pipeline"]}
        rendered_template = self.render_template(body_template, body_metadata)
        return rendered_template

    def _get_email_metadata(self, email_metadata: dict):
        from_email_address = self.config_manager.get_config(key=SES_FROM_EMAIL_ADDRESS_PARAMETER_KEY)
        ses_template = self._get_template_from_ses(email_metadata)
        email_subject = self._render_subject(ses_template['SubjectPart'], email_metadata)
        email_body = self._render_body(ses_template['HtmlPart'], email_metadata)
        return {
            'from_address': from_email_address,
            'to_addresses': [from_email_address],
            'subject_part': email_subject,
            'html_part': email_body
        }

    def send_email(self, email_body_metadata: dict):
        kwargs = self._get_email_metadata(email_body_metadata)
        self.ses.send_email(**kwargs)
        logging.info(f'Sending email successful')
