import os
import sys

import click
import boto3
from botocore.exceptions import ClientError

PAR_DIR = os.path.abspath(os.path.dirname(__file__))
SRC_DIR = os.path.join(PAR_DIR, 'src')

sys.path.extend([PAR_DIR, SRC_DIR])

from src.config import logging
from src.helpers.template_manager import TemplateManager


@click.group('ops')
def app_cli_group():
    pass


def create_template(template_name: str):
    logging.info(f'Creating template: {template_name}')
    template_manager = TemplateManager()
    template_manager.create_template(template_name)


def update_template(template_name: str):
    logging.info(f'Updating template: {template_name}')
    template_manager = TemplateManager()
    template_manager.update_template(template_name)


@app_cli_group.command('template')
@click.argument("action", type=click.STRING)
@click.option("--template-name", type=click.STRING)
def setup_environment(action, template_name):
    if action == 'create':
        create_template(template_name)
        return
    if action == 'update':
        update_template(template_name)
        return
    raise Exception(f'Invalid template action: {action}..')


if __name__ == '__main__':
    app_cli_group.add_command(setup_environment)
    app_cli_group()
