FROM public.ecr.aws/codebuild/amazonlinux2-x86_64-standard:5.0

RUN wget -O - https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
RUN apt update && apt install terraform
