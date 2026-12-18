# rssaem_robot_guide

# 트랙 테스트 수정 코드

ros2 launch rssaem_app_pack kj_drive.launch.py model:=s speed_scale:=0.75 


# 운동 테스트 패키지 install 스크립트

cd ~/exercise_class/scripts

wget -O ~/exercise_class/scripts/install_exercise_class.sh https://raw.githubusercontent.com/jetsonai/rssaem_robot_guide/main/scripts/install_exercise_class.sh

bash ~/exercise_class/scripts/install_exercise_class.sh



1. 로봇 IP 확인 (로봇 터미널)

hostname -I

맨 앞 숫자가 로봇 IP예요 (예: 10.191.61.226). 실행 스크립트를 켜면 화면에도 주소가 나와요.

2. 실습 실행

bash ~/exercise_class/scripts/start_exercise_class.sh

브라우저에서 

http://로봇IP:8300
