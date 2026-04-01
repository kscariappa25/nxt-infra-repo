FROM public.ecr.aws/lambda/python:3.12.2025.05.04.05

COPY requirements.txt .

RUN pip install --no-cache-dir -r ./requirements.txt

COPY ./src ./

CMD [ "app.lambda_handler" ]
