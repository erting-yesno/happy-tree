# 给你的圣诞树（私密版）

每天解锁一份礼物（照片 + 一句话），想说的话可以写成卡片挂到树上。
要输入口令才能进来；没到解锁时间，礼物的照片和文字不会从数据库里发出来。

- 第 1 份：韩国时间 12 月 6 日 17:00（洛杉矶 12 月 6 日 0:00）
- 一共 17 份，第 17 份：洛杉矶 12 月 22 日 0:00
- 顶部左右两半是首尔和洛杉矶的天气和当地时间，对方那边放在左边

照片和文字都存在你自己的 Supabase 项目里，不在这个仓库里。

## 一次性设置

1. **建 Supabase 项目**：在 https://supabase.com 免费注册，新建一个项目。
2. **建表**：打开 `supabase.sql`，把里面的 `YOUR_EMAIL@example.com` 换成你自己的邮箱，然后整段粘贴到项目的 SQL Editor 里运行。
3. **关掉自由注册**：Authentication → Sign In / Providers → 关掉 “Allow new users to sign up”。这样别人没法自己注册进来。
4. **建两个账号**（Authentication → Users → Add user → Create new user，勾选 Auto Confirm User）：
   - 布置账号：你的邮箱 + 你自己的密码（和第 2 步填的邮箱一样）
   - 看树账号：邮箱填 `tree@example.com`，密码就是你们俩的**口令**（至少 6 位）
5. **填 config.js**：Project Settings → API 里复制 Project URL 和 anon public key，填进 `config.js`。
6. **开 GitHub Pages**：仓库 Settings → Pages → Branch 选 `main`、`/ (root)`，保存。

## 布置礼物

打开网站，点“我是布置这棵树的人”，用布置账号登录，再点“布置这棵树”：上传照片、写想说的话、填你们俩的名字，保存。

## 对方怎么看

把网址和口令告诉 TA。输入口令进门，到时间就能拆礼物，也能写卡片挂到树上。
