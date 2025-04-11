FROM ros2:cli

SHELL ["/bin/bash", "-c"]
COPY . /data/rosboard
WORKDIR /data/rosboard
RUN pip3 install -r requirements.txt
CMD source /opt/ros/humble/setup.bash && ./run


