import os
import sys
import logging

SRC_DIR = os.path.abspath(os.path.dirname(__file__))
ROOT_DIR = os.path.dirname(SRC_DIR)
HELPERS_DIR = os.path.join(SRC_DIR, 'helpers')

sys.path.extend([SRC_DIR, ROOT_DIR, HELPERS_DIR])

from helpers.template_manager import TemplateManager


def create_template(template_name: str):
    try:
        template_manager = TemplateManager()
        template_manager.create_template(template_name)
        return True
    except Exception as ex:
        logging.error(f'Error in refreshing token: error: {ex}')
        return False


def update_template(template_name: str):
    try:
        template_manager = TemplateManager()
        template_manager.update_template(template_name)
        return True
    except Exception as ex:
        logging.error(f'Error in refreshing token: error: {ex}')
        return False
