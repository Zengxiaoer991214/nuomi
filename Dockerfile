# 使用官方的nginx镜像作为基础镜像
FROM nginx:alpine

# 设置维护者信息
LABEL maintainer="demo-website"
LABEL description="Demo Website with Docker and CI/CD"

# 删除nginx默认的静态文件
RUN rm -rf /usr/share/nginx/html/*

# 复制网站文件到nginx的html目录
COPY index.html /usr/share/nginx/html/
COPY styles.css /usr/share/nginx/html/
COPY script.js /usr/share/nginx/html/

# 创建自定义的nginx配置文件
COPY nginx.conf /etc/nginx/nginx.conf

# 暴露80端口
EXPOSE 80

# 设置健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

# 启动nginx
CMD ["nginx", "-g", "daemon off;"]