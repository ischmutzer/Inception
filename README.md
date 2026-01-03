*This project has been created as part of the 42 curriculum by ischmutz*


# Description
Inception is a small multi‑service stack (MariaDB, WordPress, Nginx) packaged with Docker to provide a reproducible local WordPress environment.  
The main goal is to make it easy to build, run and test a WordPress site with a separate database and reverse proxy, using Docker Compose and the provided Dockerfiles.

# Instructions
Setup secrets (create these files at project root):
- secrets/db_root_password.txt
- secrets/db_password.txt
- secrets/wp_admin_password.txt
- secrets/wp_user_password.txt

Create .env file at /srcs

Build and run:
```bash
# from repository root
make all        # build + start services (detached)
```

Stop and clean:
```bash
make clean      # stop containers (keep volumes)
make db-reset   # stop containers and remove volumes (data lost)
make fclean     # destructive prune (Removes stopped containers, unused networks, dangling images and build cache)
```

Access:
- Website: https://login.42.fr/
- Admin: https://login.42.fr/wp-admin (admin password in secrets/wp_admin_password.txt, username in .env)

# Project Description

## Virtual Machines vs Docker

### Virtual Machine
Virtual Machines (also referred as VMs) emulate a physical computer, it runs its own operating system (known as guest OS) by borrowing resources (such as CPU, RAM and storage) from the host machine. It allows the user to run a secure isolated environment, acting as a safe playground for development.

Physical Hardware \
↓ \
Hypervisor (VMware, VirtualBox, etc) \
↓ \
Virtual Machine \
  ├── Guest OS (its own kernel) \
  └── Applications

### Docker
Docker is an OS-level containerization platform, which allows applications to share the OS kernel instead of running a guest OS like in a VM. It allows for the needed environment to run an application to be easily replicated in any machine, as it packages the application code together with all its dependencies and runs it in an isolated environment. 

Hardware \
↓ \
Host OS (kernel) \
↓ \
Container \
↓ \
App

### Key Differences
+ VMs run on the hardware level while containers run on an OS-level
+ VMs have their own kernel, container share the host kernel
+ VMs are fully isolated, while containers only provide an isolated environment for the needed dependencies
+ VMs tend are heavier duty which makes them slow, container are light and fast to run

## Secrets vs Environment Variables

### Environment Variables
Environment variables are key-value pairs which are injected into a process at runtime. They tend to be used to store configurations, flags and generally non-sensitive information as they are visible when running docker inspect, ps e and can be accidentally printed in logs.

### Secrets
Secrets are used to store sensitive information; such as database passwords, API keys, tokens, etc; in a secure secret store. They are not widely available and are only provided to the application when needed.

### Key Differences
+ Environment variables are used for non-sensitive information, while secrets provide a secure environment to store information
+ Environment variables are not encrypted, while secrets are
+ Environment variables are visible through process inspection, while secrets are generally not

## Docker Network vs Host Network

### Docker Networking
Docker networking defines how containers communicate with each other, with the host machine, and with external networks (LAN or internet). Docker typically achieves this by creating virtual networks and connecting containers using Linux networking primitives such as network namespaces, virtual Ethernet (veth) pairs, and Linux bridges.

### Bridge Network (Default)
When no network is specified, Docker uses the default *bridge network*. In this mode, Docker:

- Creates a *network namespace* for the container, providing an isolated networking stack
- Creates a *virtual Ethernet (veth) pair*, with:
  - One end inside the container (e.g., `eth0`)
  - The other end on the host
- Connects the host-side veth interface to a *Linux bridge*, which acts as a virtual Layer-2 switch
- Uses *NAT and iptables rules* to allow outbound and published inbound traffic

This isolation allows multiple containers to use the same ports internally without conflict.

### Host Network
When the *host* network is used, Docker does not create a new network namespace. Instead, the container shares the host’s network stack, including:

- Network interfaces
- IP addresses
- Routing table
- Port space

As a result, services inside the container bind directly to the host’s ports, which can lead to port conflicts but provides higher performance and lower networking overhead due to the absence of NAT and virtual bridging.


## Docker Volumes vs Bind Mounts
Docker volumes and bind mounts are both ways to persist data outside a container.

### Docker Volume
Docker volumes are a docker-managed storage location stored inside Docker's internal directory. 

### Bind Mount
Bind mounts are a direct mapping of a specific host directory or file into a container. The host fully controls the path, structure and permissions, which means the container is dependent on the host filesystem.

### Key Difference
Volumes are managed by Docker which makes them portable, while bind mounts are host-managed and highly dependent on the host filesystem.

# Resources
[Docker Compose Quickstart](https://docs.docker.com/compose/gettingstarted/)

[Docker Compose Tutorial](https://www.youtube.com/watch?v=DM65_JyGxCo)

[Manage Secrets in Docker Compose](https://docs.docker.com/compose/how-tos/use-secrets/)

[Nginx Explained](https://www.youtube.com/watch?v=iInUBOVeBCc&t=10s)

[Beginner’s Guide](https://nginx.org/en/docs/beginners_guide.html)

[Proxy vs Reverse Proxy vs Load Balancer | Simply Explained](https://www.youtube.com/watch?v=xo5V9g9joFs)

[Proxy vs Reverse Proxy Explained](https://www.youtube.com/watch?v=RXXRguaHZs0)

[Docker Tutorial - basic setup MariaDB in a Docker container](https://www.youtube.com/watch?v=LFSSS_wOFsg)

[How to run MySQL in a Docker container with dockerfile](https://www.youtube.com/watch?v=FrKccQUeaUE)

[Create Database | MariaDB Tutorial for Beginners](https://www.youtube.com/watch?v=8rC_FsQX7xo&list=PL3bGLnkkGnuUOB9YjjVDty6aCJApvkw8O&index=3)

[How Does MariaDB Power Your WordPress Website?](https://www.youtube.com/watch?v=4xwyXCaOhJI)

[How to backup Wordpress with MariaDB](https://www.youtube.com/watch?v=xB4ImmmzXqU)

[How to Run WordPress Locally with Docker (Easy Setup Guide!) MariaDb, PhpMyAdmin](https://www.youtube.com/watch?v=CnaROd6vyWc)

[How to Install WordPress Locally Using Docker Desktop (Step-by-Step, 2025)](https://www.youtube.com/watch?v=ABYElu6ZDTM)

[Docker Compose Volumes: Persist Data & Share Files Easily!](https://www.youtube.com/watch?v=y-sMw9937PM)

[README.md formatting](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax)

[dockerdocs: Networking overview](https://docs.docker.com/engine/network/)

## AI Usage

Mostly used AI to explain concepts in a simplified manner or to explain excerpts of information in a different way when necessary.