FROM sternenfuchs-dev:22.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y libsdl2-dev libgles2-mesa-dev libegl1-mesa-dev glslang-tools spirv-cross p7zip-full mesa-utils-extra && rm -rf /var/lib/apt/lists/*
