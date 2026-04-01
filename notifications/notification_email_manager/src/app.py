import os
import sys
import logging

SRC_DIR = os.path.abspath(os.path.dirname(__file__))
ROOT_DIR = os.path.dirname(SRC_DIR)
HELPERS_DIR = os.path.join(SRC_DIR, 'helpers')

sys.path.extend([SRC_DIR, ROOT_DIR, HELPERS_DIR])

from helpers.email_manager import EmailManager


def send_email(event: dict):
    try:
        email_manager = EmailManager()
        email_manager.send_email(event)
        return True
    except Exception as ex:
        logging.error(f'Error in refreshing token: error: {ex}')
        return False


def lambda_handler(event, context):
    logging.info(f'event: {event}, context: {context}')
    response = send_email(event)
    return {'response': "Success"}
