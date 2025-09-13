# Demo Website with Docker & CI/CD

一个现代化的演示网站，集成了Docker容器化和GitHub Actions CI/CD自动部署功能。

## 🚀 功能特性

- **现代化设计**: 响应式布局，支持移动端和桌面端
- **Docker容器化**: 使用Nginx作为Web服务器，轻量高效
- **CI/CD自动部署**: GitHub Actions自动构建和部署
- **健康检查**: 内置健康检查端点，确保服务可用性
- **自动回滚**: 部署失败时自动回滚到上一个版本
- **日志管理**: 完整的访问日志和错误日志

## 📁 项目结构

```
demo-website/
├── index.html              # 主页面
├── styles.css              # 样式文件
├── script.js               # JavaScript文件
├── Dockerfile              # Docker镜像构建文件
├── docker-compose.yml      # Docker Compose配置
├── nginx.conf              # Nginx配置文件
├── deploy.sh               # 自动部署脚本
├── .github/
│   └── workflows/
│       └── deploy.yml      # GitHub Actions工作流
├── .gitignore              # Git忽略文件
└── README.md               # 项目说明
```

## 🛠️ 本地开发

### 使用Docker运行

1. **构建并启动容器**:
   ```bash
   docker-compose up -d --build
   ```

2. **访问网站**:
   打开浏览器访问 `http://localhost`

3. **查看日志**:
   ```bash
   docker-compose logs -f
   ```

4. **停止服务**:
   ```bash
   docker-compose down
   ```

### 使用部署脚本

1. **自动部署**:
   ```bash
   ./deploy.sh
   ```

2. **回滚到上一版本**:
   ```bash
   ./deploy.sh rollback
   ```

## 🔧 配置说明

### Docker配置

- **基础镜像**: `nginx:alpine`
- **端口映射**: `80:80`
- **健康检查**: `/health` 端点
- **重启策略**: `unless-stopped`

### Nginx配置

- **Gzip压缩**: 启用，提高传输效率
- **安全头部**: 包含XSS保护、内容类型嗅探保护等
- **静态资源缓存**: CSS/JS文件缓存1年
- **错误页面**: 自定义404和5xx错误页面

## 🚀 GitHub仓库绑定和CI/CD设置

### 1. 创建GitHub仓库

1. 登录GitHub，创建新仓库
2. 仓库名称建议: `demo-website`
3. 设置为公开或私有（根据需要）

### 2. 推送代码到GitHub

```bash
# 初始化Git仓库
git init

# 添加所有文件
git add .

# 提交代码
git commit -m "Initial commit: Demo website with Docker and CI/CD"

# 添加远程仓库（替换为你的仓库地址）
git remote add origin https://github.com/你的用户名/demo-website.git

# 推送到主分支
git branch -M main
git push -u origin main
```

### 3. 配置GitHub Actions（自动触发）

推送代码后，GitHub Actions会自动:
- ✅ 运行测试（验证HTML/CSS/JS文件）
- 🔨 构建Docker镜像
- 🧪 测试Docker容器
- 📦 保存构建产物
- 🚀 自动部署（如果是main分支）

### 4. 配置自托管Runner（可选）

如果要在自己的服务器上自动部署:

1. **在服务器上安装GitHub Runner**:
   ```bash
   # 下载Runner
   mkdir actions-runner && cd actions-runner
   curl -o actions-runner-linux-x64-2.311.0.tar.gz -L https://github.com/actions/runner/releases/download/v2.311.0/actions-runner-linux-x64-2.311.0.tar.gz
   tar xzf ./actions-runner-linux-x64-2.311.0.tar.gz
   
   # 配置Runner
   ./config.sh --url https://github.com/你的用户名/demo-website --token 你的TOKEN
   
   # 启动Runner
   ./run.sh
   ```

2. **修改GitHub Actions配置**:
   在 `.github/workflows/deploy.yml` 中设置:
   ```yaml
   - name: Deploy to self-hosted server
     if: true  # 改为true启用自托管部署
   ```

## 🌐 域名绑定

### 方法1: 直接绑定（适用于VPS/云服务器）

1. **DNS设置**:
   ```
   类型: A
   名称: @ 或 www
   值: 你的服务器IP地址
   TTL: 300
   ```

2. **修改Nginx配置**:
   ```nginx
   server {
       listen 80;
       server_name 你的域名.com www.你的域名.com;
       # ... 其他配置
   }
   ```

### 方法2: 反向代理（适用于已有Web服务器）

```nginx
server {
    listen 80;
    server_name 你的域名.com;
    
    location / {
        proxy_pass http://localhost:80;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 方法3: 使用Cloudflare（推荐）

1. 将域名DNS托管到Cloudflare
2. 添加A记录指向服务器IP
3. 启用Cloudflare代理（橙色云朵）
4. 配置SSL/TLS加密

## 📊 监控和维护

### 健康检查

访问 `http://你的域名/health` 检查服务状态

### 查看容器状态

```bash
# 查看运行中的容器
docker ps

# 查看容器日志
docker logs demo-website-container

# 查看容器资源使用
docker stats demo-website-container
```

### 更新部署

1. **修改代码并推送**:
   ```bash
   git add .
   git commit -m "Update: 描述你的更改"
   git push origin main
   ```

2. **GitHub Actions自动触发**:
   - 自动测试
   - 自动构建
   - 自动部署
   - 自动重启容器

## 🔒 安全建议

1. **使用HTTPS**: 配置SSL证书
2. **定期更新**: 保持Docker镜像和依赖最新
3. **访问控制**: 限制不必要的端口访问
4. **备份策略**: 定期备份重要数据
5. **监控日志**: 定期检查访问和错误日志

## 🆘 故障排除

### 常见问题

1. **容器启动失败**:
   ```bash
   docker logs demo-website-container
   ```

2. **端口被占用**:
   ```bash
   sudo lsof -i :80
   sudo kill -9 PID
   ```

3. **健康检查失败**:
   检查Nginx配置和网站文件是否正确

4. **GitHub Actions失败**:
   查看Actions页面的详细日志

### 紧急回滚

```bash
# 快速回滚到上一版本
./deploy.sh rollback

# 或手动回滚
docker stop demo-website-container
docker rm demo-website-container
docker run -d --name demo-website-container -p 80:80 demo-website:上一个版本标签
```

## 📝 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🤝 贡献

欢迎提交Issue和Pull Request来改进这个项目！

---

**快速开始**: `docker-compose up -d --build` 然后访问 `http://localhost` 🎉