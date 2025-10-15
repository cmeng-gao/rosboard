FROM harbor.rastorigin.tech:13578/rabo/ros2:jazzy-cli

SHELL ["/bin/bash", "-c"]
COPY . /data/rosboard
WORKDIR /data/rosboard
RUN pip3 install -r requirements.txt --break-system-packages -i https://pypi.tuna.tsinghua.edu.cn/simple
COPY health_check.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/health_check.sh
HEALTHCHECK --interval=3s --timeout=3s --retries=2 --start-period=10s CMD /usr/local/bin/health_check.sh
RUN apt-get update && apt-get install -y ros-jazzy-ros-gz && apt-get clean

ADD https://github.com/krallin/tini/releases/download/v0.19.0/tini /tini
RUN chmod +x /tini
ENTRYPOINT ["/tini", "-g", "--"]
CMD source /opt/ros/jazzy/setup.bash && ./run


