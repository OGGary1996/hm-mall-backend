# 🛒 HMall - Spring Cloud Microservices Learning Project

<p align="center">
  <img src="https://img.shields.io/badge/Spring%20Boot-2.7.12-6DB33F?style=for-the-badge&logo=spring-boot" alt="Spring Boot"/>
  <img src="https://img.shields.io/badge/Spring%20Cloud-2021.0.3-6DB33F?style=for-the-badge&logo=spring" alt="Spring Cloud"/>
  <img src="https://img.shields.io/badge/Spring%20Cloud%20Alibaba-2021.0.4.0-FF6A00?style=for-the-badge" alt="Spring Cloud Alibaba"/>
  <img src="https://img.shields.io/badge/Java-17-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white" alt="Java"/>
</p>

<p align="center">
  <b>A fully-featured e-commerce backend microservices system designed for learning Spring Cloud ecosystem and key middleware</b>
</p>

<p align="center">
  <a href="#-hmall---spring-cloud-微服务学习项目">🇨🇳 中文文档</a>
</p>

---

## 📚 Project Overview

This project is an e-commerce backend microservices system built with **Spring Cloud** + **Spring Cloud Alibaba**, designed to learn and master the following core technologies through hands-on practice:

| Learning Area | Technologies Covered |
|--------------|---------------------|
| 🌐 **Microservices Architecture** | Spring Cloud Gateway, OpenFeign, Service Discovery |
| ⚙️ **Configuration Management** | Nacos Config Center, Multi-environment Config, Shared Config |
| 🔄 **Service Governance** | Sentinel Rate Limiting & Circuit Breaking, Service Degradation, FallbackFactory |
| 💬 **Message Queue** | RabbitMQ, Delay Queue, Dead Letter Queue, Message Reliability |
| 🔍 **Search Engine** | Elasticsearch, Complex Queries, Highlighting |
| 🔐 **Authentication** | JWT Token, Gateway Global Auth, User Context Propagation |
| 💾 **Distributed Transaction** | Seata AT Mode, @GlobalTransactional |
| 📊 **Data Persistence** | MyBatis-Plus, MySQL |

---

## 🏗️ System Architecture

```
                                    ┌─────────────────────────────────────┐
                                    │          Client / Frontend          │
                                    └───────────────────┬─────────────────┘
                                                        │
                                    ┌───────────────────▼─────────────────┐
                                    │        🚪 API Gateway (10010)        │
                                    │   JWT Auth · Routing · Whitelist    │
                                    └───────────────────┬─────────────────┘
                                                        │
        ┌───────────────┬───────────────┬───────────────┼───────────────┬───────────────┐
        │               │               │               │               │               │
┌───────▼───────┐┌──────▼──────┐┌───────▼───────┐┌──────▼──────┐┌───────▼───────┐       │
│  👤 User Svc  ││  📦 Item Svc ││  🛒 Cart Svc  ││ 📋 Trade Svc││  💳 Pay Svc   │       │
│   (8083)      ││   (8081)    ││   (8082)      ││   (8084)    ││   (8085)      │       │
│               ││             ││               ││             ││               │       │
│ • Auth        ││ • Item CRUD ││ • Cart Mgmt   ││ • Order     ││ • Payment     │       │
│ • Balance     ││ • Stock     ││ • Qty Update  ││ • Status    ││ • Status      │       │
│ • Address     ││ • ES Search ││               ││ • Timeout   ││               │       │
└───────────────┘└──────┬──────┘└───────────────┘└─────────────┘└───────────────┘       │
                        │                                                               │
        ┌───────────────▼───────────────┐         ┌────────────────────────────────────┤
        │     🔍 Elasticsearch          │         │         Infrastructure Layer       │
        │   Full-text Search · Highlight│         │                                    │
        └───────────────────────────────┘         │  📮 RabbitMQ   Delay/Dead Letter Q │
                                                  │  🗄️ Nacos      Discovery/Config    │
                                                  │  🛡️ Sentinel   Rate Limit/Breaker  │
                                                  │  🗃️ MySQL      Data Persistence    │
                                                  └────────────────────────────────────┘
```

---

## 🎯 Core Technical Deep Dive

### 1️⃣ Gateway Authentication (Spring Cloud Gateway)

**Location**: `hm-gateway/src/main/java/com/hmall/gateway/filter/AuthGlobalFilter.java`

```java
// Core Flow:
// 1. Check if request path is in whitelist
// 2. Get JWT Token from request header
// 3. Validate Token
// 4. Parse user ID and pass to downstream services
@Override
public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
    String path = exchange.getRequest().getPath().toString();
    if (isExcludedPath(path)) {
        return chain.filter(exchange);  // Whitelist - pass through
    }
    
    String token = exchange.getRequest().getHeaders().getFirst("authorization");
    Long userId = jwtTool.parseToken(token);
    
    // Write user info to request header for downstream services
    ServerHttpRequest newRequest = exchange.getRequest().mutate()
            .header("user-info", String.valueOf(userId))
            .build();
    return chain.filter(exchange.mutate().request(newRequest).build());
}
```

**Key Learnings**:
- Implement global filter with `GlobalFilter` + `Ordered`
- Path whitelist matching with `AntPathMatcher`
- Exception handling in WebFlux reactive model
- Request header modification & user context propagation

---

### 2️⃣ Inter-service Communication & Fallback (OpenFeign + Sentinel)

**Location**: `item-service/item-service-api/`

```java
// Feign Client Definition
@FeignClient(name = "item-service", 
             configuration = ItemClientFallbackConfig.class, 
             fallbackFactory = ItemClientFallback.class)
public interface ItemClient {
    @GetMapping("/items")
    List<ItemDTO> queryItemByIds(@RequestParam("ids") List<Long> ids);

    @PutMapping("/items/stock/deduct")
    void deductStock(@RequestBody List<OrderDetailDTO> items);
}

// FallbackFactory for Degradation
public class ItemClientFallback implements FallbackFactory<ItemClient> {
    @Override
    public ItemClient create(Throwable cause) {
        return new ItemClient() {
            @Override
            public List<ItemDTO> queryItemByIds(List<Long> ids) {
                log.error("Failed to query items from item-service:", cause);
                return Collections.emptyList();  // Return empty list as fallback
            }
            // ...
        };
    }
}
```

**Key Learnings**:
- Feign declarative HTTP client
- `FallbackFactory` vs `Fallback` (access to exception info)
- Service degradation strategy design

---

### 3️⃣ User Context Propagation (ThreadLocal + Feign Interceptor)

**Location**: `hm-common/src/main/java/com/hmall/common/`

```java
// UserContext - ThreadLocal-based user info storage
public class UserContext {
    private static final ThreadLocal<Long> tl = new ThreadLocal<>();
    public static void setUser(Long userId) { tl.set(userId); }
    public static Long getUser() { return tl.get(); }
    public static void removeUser() { tl.remove(); }
}

// Feign Request Interceptor - Cross-service user info propagation
@Bean
public RequestInterceptor requestInterceptor() {
    return template -> {
        Long userId = UserContext.getUser();
        if (userId != null) {
            template.header("user-info", userId.toString());
        }
    };
}
```

**Key Learnings**:
- ThreadLocal thread isolation principle
- MVC interceptor for extracting user info
- Feign RequestInterceptor for context propagation

---

### 4️⃣ RabbitMQ Message Queue

**Location**: `trade-service/trade-service-server/src/main/java/com/hmall/trade/`

#### Delay Queue + Dead Letter Queue (Order Timeout Handling)

```java
// Queue Configuration
@Bean
public Queue delayOrderQueue() {
    return QueueBuilder.durable(RabbitMQ.QUEUE_ORDER_DELAY)
            .deadLetterExchange(RabbitMQ.EXCHANGE_DLX_DIRECT)  // Dead letter exchange
            .deadLetterRoutingKey(RabbitMQ.ROUTING_DLX)        // Dead letter routing key
            .ttl(15 * 60 * 1000)  // 15 minutes TTL
            .build();
}

// Send delay message after order creation
rabbitTemplate.convertAndSend(
    RabbitMQ.EXCHANGE_ORDER_DELAY,
    RabbitMQ.ROUTING_ORDER_DELAY,
    order.getId(),
    msg -> {
        msg.getMessageProperties().setDeliveryMode(MessageDeliveryMode.PERSISTENT);
        return msg;
    }
);

// Listen to dead letter queue for timeout orders
@RabbitListener(queues = RabbitMQ.QUEUE_DLX)
public void onOrderTimeout(Long orderId) {
    // 1. Query order status
    // 2. Double-check payment status
    // 3. Close order + restore stock
}
```

**Message Flow**:
```
Create Order → Delay Queue(TTL=15min) → [Message Expires] → DLX Exchange → DLX Queue → Consumer handles timeout
```

**Key Learnings**:
- Implement delayed messages with TTL + Dead Letter Queue
- Message persistence for reliability
- Idempotency handling (double-check payment status)

---

### 5️⃣ Elasticsearch Full-text Search

**Location**: `item-service/item-service-server/src/main/java/com/hmall/item/es/`

```java
public SearchResponse search(ItemPageQuery query) throws IOException {
    SearchRequest searchRequest = new SearchRequest(EsConstant.ITEM_INDEX);
    SearchSourceBuilder sourceBuilder = new SearchSourceBuilder();
    
    // Bool compound query
    BoolQueryBuilder boolQuery = QueryBuilders.boolQuery();
    
    // must: Full-text search
    if (StringUtils.hasText(query.getKey())) {
        boolQuery.must(QueryBuilders.matchQuery("name", query.getKey()));
    }
    
    // filter: Exact filtering (category, brand, price range)
    if (StringUtils.hasText(query.getCategory())) {
        boolQuery.filter(QueryBuilders.termQuery("category", query.getCategory()));
    }
    
    // Highlighting
    HighlightBuilder highlightBuilder = new HighlightBuilder();
    highlightBuilder.field("name")
            .preTags("<span style='color:red;font-weight:bold;'>")
            .postTags("</span>");
    sourceBuilder.highlighter(highlightBuilder);
    
    return client.search(searchRequest, RequestOptions.DEFAULT);
}
```

**Key Learnings**:
- Bool query (must/should/must_not/filter)
- match (full-text) vs term (exact) queries
- Highlight processing
- Pagination and sorting

---

### 6️⃣ Distributed Transaction (Seata)

**Location**: `trade-service/trade-service-server/.../OrderServiceImpl.java`

```java
@Override
@GlobalTransactional  // Seata global transaction
@Transactional        // Local transaction
public Long createOrder(OrderFormDTO orderFormDTO) {
    // 1. Save order
    save(order);
    
    // 2. Save order details
    detailService.saveBatch(details);
    
    // 3. Remote call: Clear cart
    cartClient.removeByItemIds(itemIds);
    
    // 4. Remote call: Deduct stock
    itemClient.deductStock(detailDTOS);
    
    return order.getId();
}
```

**Key Learnings**:
- `@GlobalTransactional` to enable distributed transaction
- Seata AT mode working principle
- Transaction rollback and data consistency

---

## 📁 Project Structure

```
hmall/
├── 📦 hm-common/                     # Common Module
│   └── src/main/java/com/hmall/common/
│       ├── advice/                   # Global Exception Handling
│       ├── config/                   # Common Configs (Feign/MVC/MyBatis/RabbitMQ)
│       ├── domain/                   # Common Entities (DTO/PageDTO/R response)
│       ├── exception/                # Custom Exceptions
│       ├── interceptor/              # MVC Interceptors (User Info Extraction)
│       └── utils/                    # Utilities (UserContext/BeanUtils)
│
├── 🚪 hm-gateway/                    # API Gateway
│   └── src/main/java/com/hmall/gateway/
│       ├── config/                   # JWT Config, Whitelist Config
│       ├── filter/                   # Global Auth Filter
│       └── utils/                    # JWT Tool
│
├── 👤 user-service/                  # User Service
│   ├── user-service-api/             # Feign Client Interface
│   └── user-service-server/          # Service Implementation
│       ├── controller/               # User/Address Controllers
│       ├── service/                  # Business Logic
│       └── utils/                    # JWT Login Tool
│
├── 📦 item-service/                  # Item Service
│   ├── item-service-api/             # Feign Client + Fallback
│   └── item-service-server/          # Service Implementation
│       ├── controller/               # Item/Search Controllers
│       ├── es/                       # Elasticsearch Search Service
│       └── service/                  # Item Business Logic
│
├── 🛒 cart-service/                  # Cart Service
│   ├── cart-service-api/             # Feign Client Interface
│   └── cart-service-server/          # Service Implementation
│
├── 📋 trade-service/                 # Trade Service
│   ├── trade-service-api/            # Feign Client Interface
│   └── trade-service-server/         # Service Implementation
│       ├── callback/                 # RabbitMQ Callback Handlers
│       ├── config/                   # Delay/Dead Letter Queue Config
│       └── service/                  # Order Business + MQ Consumer
│
└── 💳 pay-service/                   # Payment Service
    ├── pay-service-api/              # Feign Client Interface
    └── pay-service-server/           # Service Implementation
        └── service/                  # Payment Business + MQ Producer
```

---

## 🔧 Tech Stack

| Category | Technology | Version | Description |
|----------|-----------|---------|-------------|
| **Core Framework** | Spring Boot | 2.7.12 | Base Framework |
| **Microservices** | Spring Cloud | 2021.0.3 | Microservices Suite |
| **Cloud Native** | Spring Cloud Alibaba | 2021.0.4.0 | Alibaba Cloud Components |
| **Gateway** | Spring Cloud Gateway | - | Unified Entry, Auth Routing |
| **Service Invocation** | OpenFeign | - | Declarative HTTP Client |
| **Service Discovery** | Nacos | - | Registry + Config Center |
| **Circuit Breaker** | Sentinel | - | Flow Control, Circuit Breaker |
| **Distributed TX** | Seata | - | AT Mode Distributed Transaction |
| **Message Queue** | RabbitMQ | - | Async Decoupling, Delayed Messages |
| **Search Engine** | Elasticsearch | 7.17.4 | Full-text Search |
| **Database** | MySQL | 8.0.23 | Relational Database |
| **ORM** | MyBatis-Plus | 3.4.2 | Enhanced ORM |
| **Utility** | Hutool | 5.8.11 | Java Utility Library |
| **JSON** | Fastjson | - | JSON Serialization |
| **JDK** | Java | 17 | Runtime Environment |

---

## 🚀 Quick Start

### Prerequisites

Ensure the following are installed:

- ☕ JDK 17+
- 📦 Maven 3.6+
- 🗃️ MySQL 8.0+
- 🗄️ Nacos Server
- 📮 RabbitMQ
- 🔍 Elasticsearch 7.17.x
- 🛡️ Sentinel Dashboard (optional)

### 1. Clone Repository

```bash
git clone https://github.com/your-username/hm-mall-backend.git
cd hm-mall-backend/hmall
```

### 2. Configure Nacos

Create the following shared configs in Nacos Config Center (`SHARED_GROUP` group):

| Config File | Purpose |
|-------------|---------|
| `shared-jdbc.yaml` | Database Connection |
| `shared-mybatis.yaml` | MyBatis-Plus Config |
| `shared-logging.yaml` | Logging Config |
| `shared-swagger.yaml` | API Documentation |
| `shared-feign.yaml` | Feign Client Config |
| `shared-rabbitmq.yaml` | RabbitMQ Connection |
| `shared-es.yaml` | Elasticsearch Connection |
| `shared-tc.yaml` | Seata Transaction Coordinator |

### 3. Build Project

```bash
mvn clean install -DskipTests
```

### 4. Start Services

Start in the following order:

```bash
# 1. Gateway Service
cd hm-gateway && mvn spring-boot:run

# 2. User Service
cd ../user-service/user-service-server && mvn spring-boot:run

# 3. Item Service
cd ../../item-service/item-service-server && mvn spring-boot:run

# 4. Cart Service
cd ../../cart-service/cart-service-server && mvn spring-boot:run

# 5. Trade Service
cd ../../trade-service/trade-service-server && mvn spring-boot:run

# 6. Pay Service
cd ../../pay-service/pay-service-server && mvn spring-boot:run
```

### 5. Verify Services

- Gateway: `http://localhost:10010`
- Nacos Console: `http://localhost:8848/nacos`
- Sentinel Console: `http://localhost:8090`

---

## 📡 API Endpoints

All requests go through the Gateway at `http://localhost:10010`

### 🔐 Authentication

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| POST | `/users/login` | User Login | ❌ |

### 👤 User Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| PUT | `/users/money/deduct` | Deduct User Balance |
| GET | `/addresses` | Get User Address List |

### 📦 Item Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/items/page` | Paginated Item Query |
| GET | `/items/{id}` | Get Item by ID |
| GET | `/items?ids=` | Batch Query Items |
| POST | `/items` | Create Item |
| PUT | `/items` | Update Item |
| DELETE | `/items/{id}` | Delete Item |
| PUT | `/items/stock/deduct` | Deduct Stock |

### 🔍 Search Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/search/list` | ES Item Search (category, brand, price filters) |

### 🛒 Cart Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/carts` | Get User Cart |
| POST | `/carts` | Add Item to Cart |
| PUT | `/carts` | Update Cart Item Quantity |
| DELETE | `/carts/{id}` | Remove Cart Item |

### 📋 Order Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/orders/{id}` | Get Order by ID |
| POST | `/orders` | Create Order (triggers distributed TX) |
| PUT | `/orders/{orderId}` | Mark Order as Paid |

### 💳 Payment Service

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/pay-orders` | Create Payment Order |
| POST | `/pay-orders/{id}` | Balance Payment |
| GET | `/pay-orders/biz/{id}` | Get Payment by Business Order ID |

---

## 📖 Configuration

### Environment Switching

```yaml
# bootstrap.yaml
spring:
  profiles:
    active: dev  # Options: dev / prod
```

### Bootstrap Configuration Example

```yaml
spring:
  application:
    name: item-service
  profiles:
    active: dev
  cloud:
    nacos:
      discovery:
        server-addr: ${hm.nacos.server-addr}:${hm.nacos.server-port}
      config:
        server-addr: ${hm.nacos.server-addr}:${hm.nacos.server-port}
        extension-configs:
          - data-id: item-service-${spring.profiles.active}.yaml
            group: DEFAULT_GROUP
            refresh: true
        shared-configs:
          - data-id: shared-jdbc.yaml
            group: SHARED_GROUP
            refresh: true
          - data-id: shared-mybatis.yaml
            group: SHARED_GROUP
            refresh: true
    sentinel:
      transport:
        dashboard: ${hm.sentinel.dashboard-addr}:${hm.sentinel.dashboard-port}
      http-method-specify: true
      eager: true
```

---

## 🧪 Learning Recommendations

### Learning Path

1. **Service Discovery** → Start Nacos, observe service registration
2. **Gateway Auth** → Debug `AuthGlobalFilter`, understand request interception
3. **Feign Calls** → Trace `ItemClient` calls, understand inter-service communication
4. **Message Queue** → Create an order and observe RabbitMQ message flow
5. **ES Search** → Test item search, observe DSL query construction
6. **Distributed TX** → Simulate order creation failure, observe Seata rollback

### Debugging Tips

- Enable Feign logs: `feign.client.config.default.loggerLevel: FULL`
- Monitor Sentinel flow control: Access Sentinel Dashboard
- RabbitMQ Management: `http://localhost:15672`
- ES Query debugging: Use Kibana Dev Tools

---

## 📝 License

MIT License

---

<p align="center">
  <b>⭐ If this project helps your learning, please give it a Star!</b>
</p>

---

---

# 🛒 HMall - Spring Cloud 微服务学习项目

<p align="center">
  <img src="https://img.shields.io/badge/Spring%20Boot-2.7.12-6DB33F?style=for-the-badge&logo=spring-boot" alt="Spring Boot"/>
  <img src="https://img.shields.io/badge/Spring%20Cloud-2021.0.3-6DB33F?style=for-the-badge&logo=spring" alt="Spring Cloud"/>
  <img src="https://img.shields.io/badge/Spring%20Cloud%20Alibaba-2021.0.4.0-FF6A00?style=for-the-badge" alt="Spring Cloud Alibaba"/>
  <img src="https://img.shields.io/badge/Java-17-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white" alt="Java"/>
</p>

<p align="center">
  <b>一个功能完整的电商后台微服务系统，专为学习 Spring Cloud 生态和关键中间件而设计</b>
</p>

<p align="center">
  <a href="#-hmall---spring-cloud-microservices-learning-project">🇬🇧 English Documentation</a>
</p>

---

## 📚 项目简介

本项目是一个基于 **Spring Cloud** + **Spring Cloud Alibaba** 构建的电商后台微服务系统，旨在通过实战方式学习和掌握以下核心技术：

| 学习领域 | 涵盖技术 |
|---------|---------|
| 🌐 **微服务架构** | Spring Cloud Gateway、OpenFeign、服务注册发现 |
| ⚙️ **配置管理** | Nacos 配置中心、多环境配置、共享配置 |
| 🔄 **服务治理** | Sentinel 限流熔断、服务降级、FallbackFactory |
| 💬 **消息队列** | RabbitMQ、延迟队列、死信队列、消息可靠性 |
| 🔍 **搜索引擎** | Elasticsearch、复杂查询、高亮显示 |
| 🔐 **认证鉴权** | JWT Token、网关全局鉴权、用户上下文传递 |
| 💾 **分布式事务** | Seata AT 模式、@GlobalTransactional |
| 📊 **数据持久化** | MyBatis-Plus、MySQL |

---

## 🏗️ 系统架构

```
                                    ┌─────────────────────────────────────┐
                                    │            客户端 / 前端             │
                                    └───────────────────┬─────────────────┘
                                                        │
                                    ┌───────────────────▼─────────────────┐
                                    │        🚪 API Gateway (10010)        │
                                    │    JWT鉴权 · 路由转发 · 白名单配置    │
                                    └───────────────────┬─────────────────┘
                                                        │
        ┌───────────────┬───────────────┬───────────────┼───────────────┬───────────────┐
        │               │               │               │               │               │
┌───────▼───────┐┌──────▼──────┐┌───────▼───────┐┌──────▼──────┐┌───────▼───────┐       │
│  👤 用户服务   ││  📦 商品服务 ││  🛒 购物车服务 ││  📋 交易服务 ││  💳 支付服务   │       │
│   (8083)      ││   (8081)    ││   (8082)      ││   (8084)    ││   (8085)      │       │
│               ││             ││               ││             ││               │       │
│ • 用户认证    ││ • 商品CRUD  ││ • 购物车管理  ││ • 订单创建  ││ • 支付处理    │       │
│ • 余额管理    ││ • 库存扣减  ││ • 数量更新    ││ • 状态管理  ││ • 状态查询    │       │
│ • 地址管理    ││ • ES搜索    ││               ││ • 超时处理  ││               │       │
└───────────────┘└──────┬──────┘└───────────────┘└─────────────┘└───────────────┘       │
                        │                                                               │
        ┌───────────────▼───────────────┐         ┌────────────────────────────────────┤
        │     🔍 Elasticsearch          │         │           基础设施层               │
        │     全文搜索 · 高亮显示        │         │                                    │
        └───────────────────────────────┘         │  📮 RabbitMQ    延迟队列/死信队列  │
                                                  │  🗄️ Nacos       服务发现/配置中心  │
                                                  │  🛡️ Sentinel    限流/熔断/降级    │
                                                  │  🗃️ MySQL       数据持久化        │
                                                  └────────────────────────────────────┘
```

---

## 🎯 核心技术点详解

### 1️⃣ 网关鉴权 (Spring Cloud Gateway)

**实现位置**: `hm-gateway/src/main/java/com/hmall/gateway/filter/AuthGlobalFilter.java`

```java
// 核心流程：
// 1. 检查请求路径是否在白名单中
// 2. 从请求头获取 JWT Token
// 3. 验证 Token 有效性
// 4. 解析用户ID并传递给下游服务
@Override
public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
    String path = exchange.getRequest().getPath().toString();
    if (isExcludedPath(path)) {
        return chain.filter(exchange);  // 白名单直接放行
    }
    
    String token = exchange.getRequest().getHeaders().getFirst("authorization");
    Long userId = jwtTool.parseToken(token);
    
    // 将用户信息写入请求头，传递给下游服务
    ServerHttpRequest newRequest = exchange.getRequest().mutate()
            .header("user-info", String.valueOf(userId))
            .build();
    return chain.filter(exchange.mutate().request(newRequest).build());
}
```

**学习要点**:
- `GlobalFilter` + `Ordered` 实现全局过滤器
- `AntPathMatcher` 实现路径白名单匹配
- WebFlux 响应式编程模型下的异常处理
- 请求头修改与用户上下文传递

---

### 2️⃣ 服务间调用与降级 (OpenFeign + Sentinel)

**实现位置**: `item-service/item-service-api/`

```java
// Feign 客户端定义
@FeignClient(name = "item-service", 
             configuration = ItemClientFallbackConfig.class, 
             fallbackFactory = ItemClientFallback.class)
public interface ItemClient {
    @GetMapping("/items")
    List<ItemDTO> queryItemByIds(@RequestParam("ids") List<Long> ids);

    @PutMapping("/items/stock/deduct")
    void deductStock(@RequestBody List<OrderDetailDTO> items);
}

// FallbackFactory 降级处理
public class ItemClientFallback implements FallbackFactory<ItemClient> {
    @Override
    public ItemClient create(Throwable cause) {
        return new ItemClient() {
            @Override
            public List<ItemDTO> queryItemByIds(List<Long> ids) {
                log.error("调用item-service服务查询商品信息失败：", cause);
                return Collections.emptyList();  // 降级返回空列表
            }
            // ...
        };
    }
}
```

**学习要点**:
- Feign 声明式 HTTP 客户端
- `FallbackFactory` vs `Fallback` 的区别（可获取异常信息）
- 服务降级策略设计

---

### 3️⃣ 用户上下文传递 (ThreadLocal + Feign Interceptor)

**实现位置**: `hm-common/src/main/java/com/hmall/common/`

```java
// UserContext - 基于 ThreadLocal 存储用户信息
public class UserContext {
    private static final ThreadLocal<Long> tl = new ThreadLocal<>();
    public static void setUser(Long userId) { tl.set(userId); }
    public static Long getUser() { return tl.get(); }
    public static void removeUser() { tl.remove(); }
}

// Feign 请求拦截器 - 跨服务传递用户信息
@Bean
public RequestInterceptor requestInterceptor() {
    return template -> {
        Long userId = UserContext.getUser();
        if (userId != null) {
            template.header("user-info", userId.toString());
        }
    };
}
```

**学习要点**:
- ThreadLocal 线程隔离原理
- MVC 拦截器提取用户信息
- Feign RequestInterceptor 传递上下文

---

### 4️⃣ RabbitMQ 消息队列

**实现位置**: `trade-service/trade-service-server/src/main/java/com/hmall/trade/`

#### 延迟队列 + 死信队列（订单超时处理）

```java
// 队列配置
@Bean
public Queue delayOrderQueue() {
    return QueueBuilder.durable(RabbitMQ.QUEUE_ORDER_DELAY)
            .deadLetterExchange(RabbitMQ.EXCHANGE_DLX_DIRECT)  // 死信交换机
            .deadLetterRoutingKey(RabbitMQ.ROUTING_DLX)        // 死信路由键
            .ttl(15 * 60 * 1000)  // 15分钟过期
            .build();
}

// 订单创建后发送延迟消息
rabbitTemplate.convertAndSend(
    RabbitMQ.EXCHANGE_ORDER_DELAY,
    RabbitMQ.ROUTING_ORDER_DELAY,
    order.getId(),
    msg -> {
        msg.getMessageProperties().setDeliveryMode(MessageDeliveryMode.PERSISTENT);
        return msg;
    }
);

// 监听死信队列处理超时订单
@RabbitListener(queues = RabbitMQ.QUEUE_DLX)
public void onOrderTimeout(Long orderId) {
    // 1. 查询订单状态
    // 2. 二次确认支付流水
    // 3. 关闭订单 + 恢复库存
}
```

**消息流转图**:
```
创建订单 → 延迟队列(TTL=15min) → [消息过期] → 死信交换机 → 死信队列 → 消费者处理超时
```

**学习要点**:
- TTL + 死信队列实现延迟消息
- 消息持久化保证可靠性
- 幂等性处理（二次确认支付状态）

---

### 5️⃣ Elasticsearch 全文搜索

**实现位置**: `item-service/item-service-server/src/main/java/com/hmall/item/es/`

```java
public SearchResponse search(ItemPageQuery query) throws IOException {
    SearchRequest searchRequest = new SearchRequest(EsConstant.ITEM_INDEX);
    SearchSourceBuilder sourceBuilder = new SearchSourceBuilder();
    
    // Bool 组合查询
    BoolQueryBuilder boolQuery = QueryBuilders.boolQuery();
    
    // must: 全文检索
    if (StringUtils.hasText(query.getKey())) {
        boolQuery.must(QueryBuilders.matchQuery("name", query.getKey()));
    }
    
    // filter: 精确过滤（分类、品牌、价格区间）
    if (StringUtils.hasText(query.getCategory())) {
        boolQuery.filter(QueryBuilders.termQuery("category", query.getCategory()));
    }
    
    // 高亮显示
    HighlightBuilder highlightBuilder = new HighlightBuilder();
    highlightBuilder.field("name")
            .preTags("<span style='color:red;font-weight:bold;'>")
            .postTags("</span>");
    sourceBuilder.highlighter(highlightBuilder);
    
    return client.search(searchRequest, RequestOptions.DEFAULT);
}
```

**学习要点**:
- Bool 查询（must/should/must_not/filter）
- match 全文检索 vs term 精确匹配
- 高亮显示处理
- 分页排序

---

### 6️⃣ 分布式事务 (Seata)

**实现位置**: `trade-service/trade-service-server/.../OrderServiceImpl.java`

```java
@Override
@GlobalTransactional  // Seata 全局事务
@Transactional        // 本地事务
public Long createOrder(OrderFormDTO orderFormDTO) {
    // 1. 保存订单
    save(order);
    
    // 2. 保存订单详情
    detailService.saveBatch(details);
    
    // 3. 远程调用：清理购物车
    cartClient.removeByItemIds(itemIds);
    
    // 4. 远程调用：扣减库存
    itemClient.deductStock(detailDTOS);
    
    return order.getId();
}
```

**学习要点**:
- `@GlobalTransactional` 开启分布式事务
- Seata AT 模式工作原理
- 事务回滚与数据一致性

---

## 📁 项目结构

```
hmall/
├── 📦 hm-common/                     # 公共模块
│   └── src/main/java/com/hmall/common/
│       ├── advice/                   # 全局异常处理
│       ├── config/                   # 公共配置 (Feign/MVC/MyBatis/RabbitMQ)
│       ├── domain/                   # 公共实体 (DTO/PageDTO/R统一响应)
│       ├── exception/                # 自定义异常
│       ├── interceptor/              # MVC拦截器 (用户信息提取)
│       └── utils/                    # 工具类 (UserContext/BeanUtils)
│
├── 🚪 hm-gateway/                    # API 网关
│   └── src/main/java/com/hmall/gateway/
│       ├── config/                   # JWT配置、白名单配置
│       ├── filter/                   # 全局鉴权过滤器
│       └── utils/                    # JWT工具类
│
├── 👤 user-service/                  # 用户服务
│   ├── user-service-api/             # Feign 客户端接口
│   └── user-service-server/          # 服务实现
│       ├── controller/               # 用户/地址 Controller
│       ├── service/                  # 业务逻辑
│       └── utils/                    # JWT 登录工具
│
├── 📦 item-service/                  # 商品服务
│   ├── item-service-api/             # Feign 客户端 + Fallback
│   └── item-service-server/          # 服务实现
│       ├── controller/               # 商品/搜索 Controller
│       ├── es/                       # Elasticsearch 搜索服务
│       └── service/                  # 商品业务逻辑
│
├── 🛒 cart-service/                  # 购物车服务
│   ├── cart-service-api/             # Feign 客户端接口
│   └── cart-service-server/          # 服务实现
│
├── 📋 trade-service/                 # 交易服务
│   ├── trade-service-api/            # Feign 客户端接口
│   └── trade-service-server/         # 服务实现
│       ├── callback/                 # RabbitMQ 回调处理
│       ├── config/                   # 延迟队列/死信队列配置
│       └── service/                  # 订单业务 + MQ消费者
│
└── 💳 pay-service/                   # 支付服务
    ├── pay-service-api/              # Feign 客户端接口
    └── pay-service-server/           # 服务实现
        └── service/                  # 支付业务 + MQ生产者
```

---

## 🔧 技术栈

| 分类 | 技术 | 版本 | 说明 |
|-----|------|------|------|
| **核心框架** | Spring Boot | 2.7.12 | 基础框架 |
| **微服务** | Spring Cloud | 2021.0.3 | 微服务套件 |
| **云原生** | Spring Cloud Alibaba | 2021.0.4.0 | 阿里云组件 |
| **网关** | Spring Cloud Gateway | - | 统一入口、鉴权路由 |
| **服务调用** | OpenFeign | - | 声明式 HTTP 客户端 |
| **服务发现** | Nacos | - | 注册中心 + 配置中心 |
| **熔断降级** | Sentinel | - | 流量控制、熔断保护 |
| **分布式事务** | Seata | - | AT 模式分布式事务 |
| **消息队列** | RabbitMQ | - | 异步解耦、延迟消息 |
| **搜索引擎** | Elasticsearch | 7.17.4 | 全文搜索 |
| **数据库** | MySQL | 8.0.23 | 关系型数据库 |
| **ORM** | MyBatis-Plus | 3.4.2 | 增强型 ORM |
| **工具库** | Hutool | 5.8.11 | Java 工具类库 |
| **JSON** | Fastjson | - | JSON 序列化 |
| **JDK** | Java | 17 | 运行环境 |

---

## 🚀 快速开始

### 环境准备

确保已安装以下组件：

- ☕ JDK 17+
- 📦 Maven 3.6+
- 🗃️ MySQL 8.0+
- 🗄️ Nacos Server
- 📮 RabbitMQ
- 🔍 Elasticsearch 7.17.x
- 🛡️ Sentinel Dashboard（可选）

### 1. 克隆项目

```bash
git clone https://github.com/your-username/hm-mall-backend.git
cd hm-mall-backend/hmall
```

### 2. 配置 Nacos

在 Nacos 配置中心创建以下共享配置（`SHARED_GROUP` 分组）：

| 配置文件 | 用途 |
|---------|------|
| `shared-jdbc.yaml` | 数据库连接配置 |
| `shared-mybatis.yaml` | MyBatis-Plus 配置 |
| `shared-logging.yaml` | 日志配置 |
| `shared-swagger.yaml` | API 文档配置 |
| `shared-feign.yaml` | Feign 客户端配置 |
| `shared-rabbitmq.yaml` | RabbitMQ 连接配置 |
| `shared-es.yaml` | Elasticsearch 连接配置 |
| `shared-tc.yaml` | Seata 事务协调器配置 |

### 3. 构建项目

```bash
mvn clean install -DskipTests
```

### 4. 启动服务

按以下顺序启动：

```bash
# 1. 网关服务
cd hm-gateway && mvn spring-boot:run

# 2. 用户服务
cd ../user-service/user-service-server && mvn spring-boot:run

# 3. 商品服务
cd ../../item-service/item-service-server && mvn spring-boot:run

# 4. 购物车服务
cd ../../cart-service/cart-service-server && mvn spring-boot:run

# 5. 交易服务
cd ../../trade-service/trade-service-server && mvn spring-boot:run

# 6. 支付服务
cd ../../pay-service/pay-service-server && mvn spring-boot:run
```

### 5. 验证服务

- 网关地址: `http://localhost:10010`
- Nacos 控制台: `http://localhost:8848/nacos`
- Sentinel 控制台: `http://localhost:8090`

---

## 📡 API 接口

所有请求通过网关 `http://localhost:10010` 访问

### 🔐 认证相关

| 方法 | 接口 | 描述 | 认证 |
|-----|------|------|------|
| POST | `/users/login` | 用户登录 | ❌ |

### 👤 用户服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| PUT | `/users/money/deduct` | 扣减用户余额 |
| GET | `/addresses` | 获取用户地址列表 |

### 📦 商品服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| GET | `/items/page` | 分页查询商品 |
| GET | `/items/{id}` | 根据ID查询商品 |
| GET | `/items?ids=` | 批量查询商品 |
| POST | `/items` | 新增商品 |
| PUT | `/items` | 更新商品 |
| DELETE | `/items/{id}` | 删除商品 |
| PUT | `/items/stock/deduct` | 扣减库存 |

### 🔍 搜索服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| GET | `/search/list` | ES 商品搜索（支持分类、品牌、价格过滤） |

### 🛒 购物车服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| GET | `/carts` | 查询用户购物车 |
| POST | `/carts` | 添加商品到购物车 |
| PUT | `/carts` | 更新购物车商品数量 |
| DELETE | `/carts/{id}` | 删除购物车商品 |

### 📋 订单服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| GET | `/orders/{id}` | 根据ID查询订单 |
| POST | `/orders` | 创建订单（触发分布式事务） |
| PUT | `/orders/{orderId}` | 标记订单已支付 |

### 💳 支付服务

| 方法 | 接口 | 描述 |
|-----|------|------|
| POST | `/pay-orders` | 创建支付单 |
| POST | `/pay-orders/{id}` | 余额支付 |
| GET | `/pay-orders/biz/{id}` | 根据业务订单号查询支付单 |

---

## 📖 配置说明

### 环境切换

```yaml
# bootstrap.yaml
spring:
  profiles:
    active: dev  # 可选: dev / prod
```

### Bootstrap 配置示例

```yaml
spring:
  application:
    name: item-service
  profiles:
    active: dev
  cloud:
    nacos:
      discovery:
        server-addr: ${hm.nacos.server-addr}:${hm.nacos.server-port}
      config:
        server-addr: ${hm.nacos.server-addr}:${hm.nacos.server-port}
        extension-configs:
          - data-id: item-service-${spring.profiles.active}.yaml
            group: DEFAULT_GROUP
            refresh: true
        shared-configs:
          - data-id: shared-jdbc.yaml
            group: SHARED_GROUP
            refresh: true
          - data-id: shared-mybatis.yaml
            group: SHARED_GROUP
            refresh: true
    sentinel:
      transport:
        dashboard: ${hm.sentinel.dashboard-addr}:${hm.sentinel.dashboard-port}
      http-method-specify: true
      eager: true
```

---

## 🧪 学习建议

### 入门路线

1. **服务注册发现** → 启动 Nacos，观察服务注册情况
2. **网关鉴权** → 调试 `AuthGlobalFilter`，理解请求拦截流程
3. **Feign 调用** → 跟踪 `ItemClient` 调用，理解服务间通信
4. **消息队列** → 创建订单后观察 RabbitMQ 消息流转
5. **ES 搜索** → 测试商品搜索，观察 DSL 查询构建过程
6. **分布式事务** → 模拟订单创建异常，观察 Seata 回滚

### 调试技巧

- 开启 Feign 日志: `feign.client.config.default.loggerLevel: FULL`
- 查看 Sentinel 流控: 访问 Sentinel Dashboard
- RabbitMQ 管理界面: `http://localhost:15672`
- ES 查询调试: 使用 Kibana Dev Tools

---

## 📝 License

MIT License

---

<p align="center">
  <b>⭐ 如果这个项目对你的学习有帮助，欢迎 Star！</b>
</p>
