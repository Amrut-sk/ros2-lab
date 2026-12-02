# 🧩 my_cliserv_package_interfaces: custom service definition

`ROS IDL` · `rosidl` · `ament_cmake` · **Status: done**

Defines the `Add` service used by [`my_cliserv_package`](../my_cliserv_package):

```
# srv/Add.srv
int64 a
int64 b
---
int64 sum
```

## Check it

```bash
ros2 interface show my_cliserv_package_interfaces/srv/Add
```

## What I learned

- Interfaces live in their own `ament_cmake` package, so C++ and Python nodes can both depend on them.
- `rosidl_generate_interfaces` generates the C++ headers (`my_cliserv_package_interfaces/srv/add.hpp`) at build time.
- `package.xml` needs `rosidl_default_generators` (build) and `rosidl_default_runtime` (exec), plus the `rosidl_interface_packages` group.

[← Back to overview](../../README.md)
