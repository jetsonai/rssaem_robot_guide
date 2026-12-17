#!/usr/bin/env bash
# 운동 실습 프로그램만 강제로 끄기 (start_exercise_class.sh 창을 닫아 버렸을 때)
# bringup 과 rosbridge 는 다른 실습에서도 쓰므로 끄지 않는다. 필요하면 RSSAEM_STOP_ALL=1
for p in pose_runner.py healthcare_server.py exercise_fx_node.py robot_nodes/camera_pub.py; do
  pkill -INT -f "$p" && echo "끔: $p"
done
if [[ "${RSSAEM_STOP_ALL:-0}" == "1" ]]; then
  pkill -INT -f rosbridge_websocket && echo "끔: rosbridge"
  pkill -INT -f "rssaem_bringup rssaem.launch.py" && echo "끔: bringup"
fi
sleep 2
pkill -f pose_runner.py; pkill -f healthcare_server.py; pkill -f exercise_fx_node.py; pkill -f robot_nodes/camera_pub.py
echo "완료"
