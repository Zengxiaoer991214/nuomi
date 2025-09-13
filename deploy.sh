#!/bin/bash

# 自动部署脚本
# 用于在服务器上自动构建和部署Docker容器

set -e  # 遇到错误立即退出

# 配置变量
IMAGE_NAME="demo-website"
CONTAINER_NAME="demo-website-container"
PORT="80"
HEALTH_CHECK_URL="http://localhost/health"
MAX_WAIT_TIME=60

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查Docker是否安装
check_docker() {
    if ! command -v docker &> /dev/null; then
        log_error "Docker未安装，请先安装Docker"
        exit 1
    fi
    log_info "Docker已安装"
}

# 检查端口是否被占用
check_port() {
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; then
        log_warning "端口 $PORT 已被占用"
        # 尝试停止现有容器
        stop_container
    else
        log_info "端口 $PORT 可用"
    fi
}

# 停止并删除现有容器
stop_container() {
    log_info "停止现有容器..."
    
    if docker ps -q -f name=$CONTAINER_NAME | grep -q .; then
        docker stop $CONTAINER_NAME
        log_info "容器已停止"
    else
        log_info "没有运行中的容器"
    fi
    
    if docker ps -aq -f name=$CONTAINER_NAME | grep -q .; then
        docker rm $CONTAINER_NAME
        log_info "容器已删除"
    fi
}

# 构建Docker镜像
build_image() {
    log_info "构建Docker镜像..."
    
    # 添加构建时间标签
    BUILD_TIME=$(date +"%Y%m%d_%H%M%S")
    
    docker build -t $IMAGE_NAME:latest -t $IMAGE_NAME:$BUILD_TIME .
    
    if [ $? -eq 0 ]; then
        log_success "Docker镜像构建成功"
    else
        log_error "Docker镜像构建失败"
        exit 1
    fi
}

# 启动新容器
start_container() {
    log_info "启动新容器..."
    
    docker run -d \
        --name $CONTAINER_NAME \
        -p $PORT:80 \
        --restart unless-stopped \
        --health-cmd="curl -f http://localhost/health || exit 1" \
        --health-interval=30s \
        --health-timeout=10s \
        --health-retries=3 \
        $IMAGE_NAME:latest
    
    if [ $? -eq 0 ]; then
        log_success "容器启动成功"
    else
        log_error "容器启动失败"
        exit 1
    fi
}

# 等待容器健康检查
wait_for_health() {
    log_info "等待容器健康检查..."
    
    local wait_time=0
    while [ $wait_time -lt $MAX_WAIT_TIME ]; do
        if curl -f $HEALTH_CHECK_URL >/dev/null 2>&1; then
            log_success "健康检查通过"
            return 0
        fi
        
        sleep 5
        wait_time=$((wait_time + 5))
        log_info "等待中... ($wait_time/${MAX_WAIT_TIME}s)"
    done
    
    log_error "健康检查超时"
    return 1
}

# 清理旧镜像
cleanup_images() {
    log_info "清理旧镜像..."
    
    # 保留最新的3个镜像版本
    OLD_IMAGES=$(docker images $IMAGE_NAME --format "table {{.Repository}}:{{.Tag}}\t{{.CreatedAt}}" | grep -v latest | tail -n +4 | awk '{print $1}')
    
    if [ ! -z "$OLD_IMAGES" ]; then
        echo "$OLD_IMAGES" | xargs docker rmi
        log_info "旧镜像已清理"
    else
        log_info "没有需要清理的旧镜像"
    fi
    
    # 清理悬空镜像
    docker image prune -f
}

# 显示部署信息
show_deployment_info() {
    log_success "=== 部署完成 ==="
    echo "容器名称: $CONTAINER_NAME"
    echo "镜像名称: $IMAGE_NAME:latest"
    echo "访问地址: http://localhost:$PORT"
    echo "健康检查: $HEALTH_CHECK_URL"
    echo "容器状态:"
    docker ps -f name=$CONTAINER_NAME --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# 回滚函数
rollback() {
    log_warning "开始回滚..."
    
    # 停止当前容器
    stop_container
    
    # 查找上一个版本的镜像
    PREVIOUS_IMAGE=$(docker images $IMAGE_NAME --format "{{.Repository}}:{{.Tag}}" | grep -v latest | head -n 1)
    
    if [ ! -z "$PREVIOUS_IMAGE" ]; then
        log_info "回滚到镜像: $PREVIOUS_IMAGE"
        
        docker run -d \
            --name $CONTAINER_NAME \
            -p $PORT:80 \
            --restart unless-stopped \
            $PREVIOUS_IMAGE
        
        if wait_for_health; then
            log_success "回滚成功"
        else
            log_error "回滚失败"
        fi
    else
        log_error "没有找到可回滚的镜像版本"
    fi
}

# 主函数
main() {
    log_info "开始自动部署..."
    
    # 检查参数
    if [ "$1" = "rollback" ]; then
        rollback
        exit 0
    fi
    
    # 执行部署步骤
    check_docker
    check_port
    stop_container
    build_image
    start_container
    
    if wait_for_health; then
        cleanup_images
        show_deployment_info
        log_success "部署成功完成！"
    else
        log_error "部署失败，尝试回滚..."
        rollback
        exit 1
    fi
}

# 捕获中断信号
trap 'log_error "部署被中断"; exit 1' INT TERM

# 执行主函数
main "$@"