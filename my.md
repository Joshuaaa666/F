docker build -t freeart3d . --network host

ssh wangyirong@120.232.132.27
# 密码输入：X!n9ChenW@ng (输入时不显示字符)

tmux new -s freeart3d
tmux attach -t freeart3d