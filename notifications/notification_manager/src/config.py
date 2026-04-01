import os
import logging

APP_NAME = 'code-artifact-token-manager'
logging.getLogger().setLevel(logging.INFO)

DEFAULT_REGION = os.environ.get('SERVICE_REGION', 'us-east-1')
BASE_TEMPLATES_DIR = os.environ.get('BASE_TEMPLATES_DIR', '')
if not BASE_TEMPLATES_DIR:
    raise Exception(f'Template dir: {BASE_TEMPLATES_DIR} is not provided.')

BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME = os.environ.get(
    'BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME',
    'build_success_notification.html'
)
BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME = os.environ.get(
    'BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME',
    'build_failure_notification.html'
)

SUBJECT_TEMPLATES = {
    "build-success-notification": "Success: Build Status - {{project_name}}",
    "build-failure-notification": "Failed: Build Status - {{project_name}}"
}
