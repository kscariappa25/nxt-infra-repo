import os
import sys
import yaml

import click

PAR_DIR = os.path.abspath(os.path.dirname(__file__))
SRC_DIR = os.path.join(PAR_DIR, 'src')

sys.path.extend([PAR_DIR, SRC_DIR])


@click.group('ops')
def app_cli_group():
    pass


def read_yaml(file_path: str):
    with open(file_path, 'r', encoding='utf8') as values_file_reader:
        yaml_data = yaml.safe_load(values_file_reader)
    return yaml_data


def save_yaml(file_path: str, data: dict):
    with open(file_path, 'w', encoding='utf8') as values_file_reader:
        yaml.safe_dump(data, values_file_reader)


def update_helm_values_yaml(
        values_yaml_path: str, image_repo_url: str, image_tag: str
    ):
    data = read_yaml(values_yaml_path)
    data['image']['repository'] = image_repo_url
    data['image']['tag'] = image_tag
    data['podAnnotations']['applicationVersion'] = image_tag
    save_yaml(values_yaml_path, data)


def update_helm(
        project_name: str,
        aws_account_id: str,
        region: str,
        image_tag: str,
        chart_dir: str,
        values_file_name: str
    ):
    if not aws_account_id:
        raise Exception('AWS Account Id not provided..')
    if not region:
        raise Exception('AWS Account Region not provided..')
    if not (chart_dir and os.path.isdir(chart_dir)):
        raise Exception(f'Chart dir is not valid..')
    if not values_file_name:
        raise Exception(f'Values file name not provided.')
    ecr_repo_url = f'{aws_account_id}.dkr.ecr.{region}.amazonaws.com/'\
                f'{project_name}-container-repo'
    values_file_path = os.path.join(chart_dir, values_file_name)
    update_helm_values_yaml(values_file_path, ecr_repo_url, image_tag)


@app_cli_group.command('helm')
@click.argument("action", type=click.STRING)
@click.option("--project-name", type=click.STRING)
@click.option("--aws-account-id", type=click.STRING)
@click.option("--region", type=click.STRING)
@click.option("--image-tag", type=click.STRING)
@click.option("--chart-dir", type=click.STRING)
@click.option("--values-file-name", type=click.STRING)
def setup_environment(
    action: str,
    project_name: str,
    aws_account_id: str,
    region: str,
    image_tag: str,
    chart_dir: str,
    values_file_name: str
):
    if action == 'update-values':
        update_helm(
            project_name,
            aws_account_id,
            region,
            image_tag,
            chart_dir,
            values_file_name
        )
        return
    raise Exception(f'Invalid action: {action}..')


if __name__ == '__main__':
    app_cli_group.add_command(setup_environment)
    app_cli_group()
