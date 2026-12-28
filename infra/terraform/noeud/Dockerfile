FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server python3 python3-apt sudo \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd \
 && useradd -m -s /bin/bash deploy \
 && usermod -p '*' deploy \
 && echo "deploy ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/deploy \
 && chmod 440 /etc/sudoers.d/deploy
# Chaque membre utilise sa propre cle : elle est fournie par Terraform, pas par Git
ARG CLE_PUBLIQUE
RUN mkdir -p /home/deploy/.ssh \
 && echo "$CLE_PUBLIQUE" > /home/deploy/.ssh/authorized_keys \
 && chown -R deploy:deploy /home/deploy/.ssh \
 && chmod 700 /home/deploy/.ssh \
 && chmod 600 /home/deploy/.ssh/authorized_keys
EXPOSE 22 80
CMD ["/usr/sbin/sshd", "-D", "-e"]
