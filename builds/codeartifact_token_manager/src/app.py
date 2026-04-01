import os
import sys
import logging

SRC_DIR = os.path.abspath(os.path.dirname(__file__))
ROOT_DIR = os.path.dirname(SRC_DIR)
HELPERS_DIR = os.path.join(SRC_DIR, 'helpers')

sys.path.extend([SRC_DIR, ROOT_DIR, HELPERS_DIR])

from helpers.token_manager import TokenManager


def check_and_refresh_token() -> bool:
    try:
        token_manager = TokenManager()
        token_manager.check_and_refresh_codeartifact_auth_token()
        return True
    except Exception as ex:
        logging.error(f'Error in refreshing token: error: {ex}')
        return False


def lambda_handler(event, context):
    logging.info(f'event: {event}, context: {context}')
    response = check_and_refresh_token()
    return {'response': response}
