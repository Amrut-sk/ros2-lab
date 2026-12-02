# 🔁 my_cliserv_package: service client and server

`C++` · `rclcpp` · `services` · **Status: done**

- `server_node` offers `/add_two_ints` and returns `a + b`.
- `client_node X Y` waits for the service, sends one request, and prints the result.

```mermaid
sequenceDiagram
    participant C as client_node
    participant S as server_node
    C->>C: wait_for_service(1 s), retry
    C->>S: Add.Request {a: 3, b: 4}
    S-->>C: Add.Response {sum: 7}
    C->>C: log "Sum: 7"
```

## Run

```bash
ros2 run my_cliserv_package server_node
ros2 run my_cliserv_package client_node 3 4        # → [INFO] Sum: 7
# or call it straight from the CLI:
ros2 service call /add_two_ints my_cliserv_package_interfaces/srv/Add "{a: 3, b: 4}"
```

## What I learned

- Topics are for streams; services are for one-off request/response calls where you need an answer.
- Service calls are asynchronous: `async_send_request` returns a future, and `spin_until_future_complete` drives it.
- A client should handle the server not being up yet (`wait_for_service` loop) and Ctrl+C while waiting.

[← Back to overview](../../README.md)
