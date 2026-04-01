import os
import logging

APP_NAME = 'code-artifact-token-manager'
logging.getLogger().setLevel(logging.INFO)

DEFAULT_REGION = os.environ.get('SERVICE_REGION', 'us-east-1')

BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME = os.environ.get(
    'BUILD_SUCCESS_NOTIFICATION_TEMPLATE_NAME',
    'build-success-notification'
)

BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME = os.environ.get(
    'BUILD_FAILURE_NOTIFICATION_TEMPLATE_NAME',
    'build-failure-notification'
)

SES_FROM_EMAIL_ADDRESS_PARAMETER_KEY = '/nextgen/notifications/email/from'
