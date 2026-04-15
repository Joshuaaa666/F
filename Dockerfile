# 使用你指定的 CUDA 11.8基础镜像
FROM docker.1ms.run/nvidia/cuda:11.8.0-devel-ubuntu22.04

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV CUDA_HOME=/usr/local/cuda
ENV PATH="/opt/conda/bin:${PATH}"
ENV TORCH_CUDA_ARCH_LIST="8.0"
# 1. 安装系统依赖 (编译 3D 库和 Blender 相关环境必需)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    curl \
    wget \
    ca-certificates \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    libegl1-mesa \
    freeglut3-dev \
    libosmesa6-dev \
    ninja-build \
    libxkbcommon0\
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. 安装 Miniconda
RUN wget https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh && \
    bash /tmp/miniconda.sh -b -p /opt/conda && \
    rm /tmp/miniconda.sh && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r && \
    conda update -n base -c defaults conda -y

# 3. 创建 Conda 环境并安装 Python 3.10
RUN conda create -n fa3d python=3.10 -y
# 切换 Shell 以便后续 RUN 指令在 conda 环境下执行
SHELL ["conda", "run", "-n", "fa3d", "/bin/bash", "-c"]
# 4. 关键步骤：先将本地所有包 COPY 进去

# 4. 基础深度学习库安装
COPY fa3d_packages/ /tmp/fa3d_packages/
RUN pip install /tmp/fa3d_packages/torch-2.4.0+cu118-cp310-cp310-linux_x86_64.whl \
    /tmp/fa3d_packages/torchvision-0.19.0+cu118-cp310-cp310-linux_x86_64.whl \
    /tmp/fa3d_packages/torchaudio-2.4.0+cu118-cp310-cp310-linux_x86_64.whl

# # 5. 安装通用 3D/CV 库
RUN pip install plotly==6.0.1 blenderproc kornia pyexr psutil ninja
RUN pip install bpy==4.0.0 --extra-index-url https://download.blender.org/pypi/

RUN pip install -U pip && \
    pip install setuptools wheel packaging pybind11 ninja cmake

RUN pip install pillow imageio imageio-ffmpeg tqdm easydict opencv-python-headless scipy ninja rembg onnxruntime trimesh xatlas pyvista pymeshfix igraph transformers


RUN pip install xformers==0.0.27.post2 --index-url https://download.pytorch.org/whl/cu118

RUN git clone --recurse-submodules https://ghfast.top/github.com/JeffreyXiang/diffoctreerast.git /tmp/extensions/diffoctreerast && \
    pip install /tmp/extensions/diffoctreerast --no-build-isolation

RUN pip install spconv-cu118

RUN git clone https://ghfast.top/github.com/autonomousvision/mip-splatting.git /tmp/extensions/mip-splatting && \
    pip install /tmp/extensions/mip-splatting/submodules/diff-gaussian-rasterization/

RUN git clone https://ghfast.top/github.com/NVlabs/nvdiffrast.git /tmp/extensions/nvdiffrast && \
    pip install /tmp/extensions/nvdiffrast --no-build-isolation


RUN pip install kaolin==0.17.0 -f https://nvidia-kaolin.s3.us-east-2.amazonaws.com/torch-2.4.0_cu118.html --no-build-isolation
    

RUN pip install git+https://ghfast.top/github.com/jukgei/diff-gaussian-rasterization.git@b1e1cb83e27923579983a9ed19640c6031112b94 --no-build-isolation
RUN pip install git+https://ghfast.top/github.com/openai/CLIP.git
RUN apt-get update && apt-get install -y libeigen3-dev

RUN pip install lpips open3d OmegaConf spaces pyexr gradio_litmodel3d multipledispatch loguru  open_clip_torch
RUN pip install gradio==5.34.2
RUN pip install diffusers
RUN pip install ninja

RUN pip install kaleido==0.2.1
RUN pip install httpx[socks]

RUN pip install utils3d
RUN pip install plyfile

RUN pip install git+https://ghfast.top/github.com/NVlabs/tiny-cuda-nn/#subdirectory=bindings/torch --no-build-isolation

# COPY flash_attn-2.8.0+cu121torch2.4-cp310-cp310-linux_x86_64.whl  /tmp/flash_attn-2.8.0+cu121torch2.4-cp310-cp310-linux_x86_64.whl  
# RUN pip install /tmp/flash_attn-2.8.0+cu121torch2.4-cp310-cp310-linux_x86_64.whl  

ENTRYPOINT ["conda", "run", "--no-capture-output", "-n", "fa3d"]
CMD ["python", "--version"]