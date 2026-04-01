import os
import sys
import json

import click

PAR_DIR = os.path.abspath(os.path.dirname(__file__))
SRC_DIR = os.path.join(PAR_DIR, 'src')

sys.path.extend([PAR_DIR, SRC_DIR])

from src.config import logging
from src.app import lambda_handler


@click.group('ops')
def app_cli_group():
    pass


def send_email():
    logging.info(f'Sending email..')
    context = None
    with open(
        os.path.join(os.path.dirname(__file__), 'test', 'failed_pipeline_event.json'),
        'r',
        encoding='utf8'
    ) as event_file:
        event = json.loads(event_file.read())
    lambda_handler(event, context)


@app_cli_group.command('email')
@click.argument("action", type=click.STRING)
def setup_environment(action):
    if action == 'send':
        send_email()
        return
    raise Exception(f'Invalid template action: {action}..')


if __name__ == '__main__':
    app_cli_group.add_command(setup_environment)
    app_cli_group()
