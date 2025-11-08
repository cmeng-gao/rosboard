FROM harbor.rastorigin.tech:13578/rabo/ros2:jazzy-cli

SHELL ["/bin/bash", "-c"]
COPY . /data/rosboard
WORKDIR /data/rosboard

RUN apt-get update && apt-get install -y python3-venv ros-jazzy-ros-gz && apt-get clean
# 创建并激活虚拟环境
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip3 install --upgrade pip && \
    pip3 install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple && pip3 cache purge

ADD https://rabo-devops.oss-cn-hangzhou.aliyuncs.com/package/zenoh-plugin-ros2dds/zenoh-bridge-ros2dds.tar.gz /tmp/zenoh-bridge-ros2dds.tar.gz
RUN tar -xzf /tmp/zenoh-bridge-ros2dds.tar.gz -C /data/rosboard && \
    chmod +x /data/rosboard/zenoh-bridge-ros2dds && \
    rm /tmp/zenoh-bridge-ros2dds.tar.gz

COPY health_check.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/health_check.sh
RUN chmod +x ./start.sh
HEALTHCHECK --interval=3s --timeout=3s --retries=2 --start-period=10s CMD /usr/local/bin/health_check.sh

ADD https://github.com/krallin/tini/releases/download/v0.19.0/tini /tini
RUN chmod +x /tini
ENTRYPOINT ["/tini", "-g", "--"]
CMD ./start.sh


