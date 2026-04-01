import os
from helpers.aws.ses import SES
from config import (
    logging,
    DEFAULT_REGION,
    BASE_TEMPLATES_DIR,
    SUBJECT_TEMPLATES
)


class TemplateManager:
    def __init__(self, region: str = DEFAULT_REGION):
        self._ses = None
        self._region = region
        self._subject_templates = SUBJECT_TEMPLATES
        self._base_template_dir = BASE_TEMPLATES_DIR
        if not os.path.isdir(self._base_template_dir):
            raise Exception(f'Template dir: {BASE_TEMPLATES_DIR} does not exist.')

    @property
    def ses(self):
        if self._ses:
            return self._ses
        self._ses = SES(region=self._region)
        return self._ses

    def get_template(self, template_name: str):
        logging.info(f'Fetching template: {template_name}')
        template_data = self.ses.get_template(template_name)
        if not template_data:
            return {}
        return {
            'subject': template_data['SubjectPart'],
            'html': template_data['HtmlPart']
        }

    def check_template_in_ses(self, template_name: str) -> bool:
        try:
            email_template_data = self.get_template(template_name)
            return email_template_data != {}
        except Exception as ex:
            raise ex

    def _get_template_path(self, template_name: str):
        return os.path.join(
            self._base_template_dir,
            f"{str.replace(template_name, '-', '_')}.html"
        )

    def get_subject_data(self, template_name: str):
        tmp_subject = self._subject_templates.get(template_name, '')
        if not tmp_subject:
            raise Exception(f'Subject for template: {template_name} does not exist.')
        return tmp_subject

    @staticmethod
    def read_template(template_file_path: str):
        tmp_template_data = ""
        with open(template_file_path, 'r', encoding='utf8') as template_file:
            tmp_template_data = template_file.read()
        return tmp_template_data

    def get_body_template_data(self, template_name: str):
        template_path = self._get_template_path(template_name)
        if not os.path.isfile(template_path):
            raise Exception(f'Template file path: {template_path} is not valid.')
        return TemplateManager.read_template(template_file_path=template_path)

    def create_template(self, template_name: str):
        logging.info(f'Fetching template: {template_name}')
        template_data = self.check_template_in_ses(template_name)
        if template_data:
            logging.info(f'Template: {template_name} already exists.')
            return template_name
        subject_data = self.get_subject_data(template_name)
        template_data = self.get_body_template_data(template_name)
        logging.info(f'Creating template: {template_name}')
        self.ses.create_template(
            template_name=template_name,
            subject_part=subject_data,
            html_part=template_data
        )

    def update_template(self, template_name: str):
        logging.info(f'Updating template: {template_name}')
        template_data = self.ses.get_template(template_name)
        if not template_data:
            logging.info(f'Template: {template_name} does not exist.')
            return template_name
        subject_data = self.get_subject_data(template_name)
        template_data = self.get_body_template_data(template_name)
        logging.info(f'Updating template: {template_name}')
        self.ses.update_template(
            template_name=template_name,
            subject_part=subject_data,
            html_part=template_data
        )
        logging.info(f'Template: {template_name} updated successfully')
