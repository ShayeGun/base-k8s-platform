# ☸️ Base Kubernetes Platform

![Kubernetes](https://img.shields.io/badge/Orchestration-Kubernetes_%7C_kubeadm-326CE5?logo=kubernetes&logoColor=white)
![Ansible](https://img.shields.io/badge/Automation-Ansible_%7C_Helmfile_%7C_OpenTofu-EE0000?logo=ansible&logoColor=white)
![Cilium](https://img.shields.io/badge/CNI_%26_LB-Cilium_eBPF-F8C517?logo=cilium&logoColor=black)
![Istio](https://img.shields.io/badge/Service_Mesh-Istio_Ambient_%28optional%29-466BB0?logo=istio&logoColor=white)
![APISIX](https://img.shields.io/badge/Gateway-Apache_APISIX-E8433E?logo=apache&logoColor=white)
![IAM](https://img.shields.io/badge/IAM-Keycloak_%7C_CloudNativePG-008AAA?logo=keycloak&logoColor=white)
![Logging](https://img.shields.io/badge/Logging-Fluent_Bit_%7C_AxoSyslog-49BDA5?logo=fluentbit&logoColor=white)
![Security](https://img.shields.io/badge/Security-Falco_%7C_SOPS_%2B_age-00B4AB?logo=linux&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Target-Ubuntu_24.04_Air--Gapped-E95420?logo=ubuntu&logoColor=white)

An Ansible-driven, air-gapped Kubernetes platform reference implementation for customer-provided on-premises infrastructure.

This project turns existing Ubuntu servers or virtual machines into a Kubernetes platform with foundational networking, gateway, storage, security, optional service-mesh, optional observability, and optional identity and access management capabilities. It is designed for environments where the customer owns the infrastructure and network, and the platform operator is responsible for installing and configuring Kubernetes and its shared services.

The repository is both a working implementation and an adaptable engineering reference. It does not provision virtual machines, depend on a particular hypervisor, or provide a complete managed Kubernetes distribution.

> **Project status:** The platform has been tested on virtual machines with a three-node control plane. The control-plane count and worker membership are configurable. Physical-server deployments and customer-specific network designs should be validated independently. This is a reference implementation, not a claim of production readiness for every environment.

---

## 🧭 Contents

- 🎯 [Goals and scope](#-goals-and-scope)
- 🏗️ [Architecture](#-architecture)
- 🧰 [Technology stack](#-technology-stack)
- 🔄 [High availability and cluster lifecycle](#-high-availability-and-cluster-lifecycle)
- 📦 [Air-gapped deployment model](#-air-gapped-deployment-model)
- ✅ [Prerequisites](#-prerequisites)
- ⚙️ [Configuration](#-configuration)
- 🚀 [Deployment](#-deployment)
- 🧩 [Platform components](#-platform-components)
- 🔐 [Secrets and security](#-secrets-and-security)
- 📊 [Logging and observability](#-logging-and-observability)
- 🤝 [Application team responsibilities](#-application-team-responsibilities)
- 🗂️ [Repository layout](#-repository-layout)
- 🧪 [Validation](#-validation)
- ⚠️ [Limitations and operational considerations](#-limitations-and-operational-considerations)
- 🗺️ [Roadmap](#-roadmap)
- 📄 [License](#-license)

---

## 🎯 Goals and scope

The platform is intended for on-premises environments where the customer provides and administers the underlying infrastructure, while the platform operator installs and configures Kubernetes and its foundational services.

The main design goals are:

- **On-premises first:** deploy onto customer-provided virtual machines or servers without depending on a particular hypervisor or cloud provider.
- **Air-gapped installation:** prepare required operating-system packages, binaries, container images, charts, OpenTofu providers, and supporting files on a connected host, then transfer them into the isolated environment before deployment.
- **Infrastructure-aware configuration:** let the infrastructure administrator provide node addresses, network interfaces, CIDR ranges, VIPs, and other environment-specific values.
- **Minimal external dependencies:** avoid requiring an internal container registry, a cloud control plane, or a customer-managed package repository for the deployment workflow.
- **Reusable automation:** use Ansible for host and Kubernetes lifecycle tasks, Helmfile and Kustomize to coordinate platform resources, and OpenTofu for profile-specific provisioning.
- **Clear ownership boundaries:** provide shared cluster capabilities while leaving application-specific deployment and lifecycle management to application teams.

### What this project does

The project automates:

1. Online preparation and packaging of the dependencies needed for an offline installation.
2. Host preparation and local package installation on the target nodes.
3. Container runtime installation and configuration.
4. Kubernetes installation and initialization with `kubeadm`.
5. A multi-control-plane topology with a stable Kubernetes API VIP.
6. Deployment of the shared platform services through Helmfile, Kustomize, and targeted OpenTofu provisioning.

### What this project does not do

The customer remains responsible for supplying the compute, network, IP allocations, and storage capacity. The project does not provision VMs, configure hypervisors, allocate customer networks, or manage the physical infrastructure lifecycle. It also does not deploy or operate application-specific workloads.

---

## 🖼️ Overview

![Overview](./assets/Base%20Kubernetes%20Platform%20Architecture.png)

*The overview image is a high-level summary. The logical architecture and platform component sections below describe the current optional components.*

---

## 🏗️ Architecture

The platform has three main layers:

1. **Customer infrastructure:** VMs or physical servers, network connectivity, IP allocations, and node-local storage capacity.
2. **Kubernetes foundation:** kubeadm-managed control-plane and worker nodes, containerd, kube-vip, and Cilium.
3. **Shared platform services:** Apache APISIX, APISIX's dedicated etcd cluster, Local Path Provisioner, optional Istio Ambient Mesh, and optional observability and IAM profiles.

### Logical architecture

```mermaid
flowchart TB
    subgraph INFRA["Customer-provided on-premises infrastructure"]
        VMS["Ubuntu 24.04 VMs or servers"]
        NET["Customer networks and IP allocations"]
        DISK["Node-local storage capacity"]
    end

    subgraph K8S["Kubernetes foundation"]
        subgraph CP["Control plane nodes — configurable count; 3 tested"]
            CP1["Manager 0\nkube-apiserver / scheduler / controller-manager"]
            CP2["Manager 1\nkube-apiserver / scheduler / controller-manager"]
            CP3["Manager 2\nkube-apiserver / scheduler / controller-manager"]
            VIP["kube-vip static Pod on each manager\nARP mode + leader election\nKubernetes API VIP"]
            ETCDK["Stacked Kubernetes etcd\nmanaged by kubeadm"]
        end
        WORKERS["Worker nodes\nconfigurable count"]
        RUNTIME["containerd · runc"]
    end

    subgraph PLATFORM["Shared platform services"]
        CILIUM["Cilium\nCNI · eBPF service handling\nL2 announcements · LoadBalancer IPAM"]
        ISTIO["Istio Ambient Mesh (optional)\nztunnel · L4 east-west traffic controls"]
        APISIX["Apache APISIX\nGateway API · north-south entry"]
        ETCDAPISIX["Separate APISIX etcd cluster\netcd operator · scheduled snapshots"]
        STORAGE["Local Path Provisioner"]
        SECURITY["Kubernetes API audit\nencryption at rest"]
        OBS["Observability profile (optional)\nFalco · Fluent Bit · Falco Sidekick"]
        SYSLOG["AxoSyslog demo destination\nreplaceable syslog backend"]
        IAM["IAM profile (optional)\nCloudNativePG PostgreSQL · PgBouncer\nKeycloak"]
    end

    APP["Application workloads\napplication-team managed"]

    VMS --> K8S
    NET --> VIP
    NET --> CILIUM
    DISK --> STORAGE
    CP --> WORKERS
    CP --> PLATFORM
    RUNTIME --> CP
    RUNTIME --> WORKERS
    APISIX --- ETCDAPISIX
    CILIUM --> ISTIO
    ISTIO --> APP
    APISIX --> APP
    APISIX --> IAM
    IAM --> APP
    STORAGE --> APP
    OBS --> SYSLOG
```

The diagram is a logical overview, not a packet-level topology. Actual traffic paths depend on workload enrollment, the optional Istio configuration, and the corresponding Gateway API configuration. Istio Ambient Mesh, the observability profile, and the IAM profile are optional and are not deployed unless explicitly enabled or selected. Control-plane nodes are reserved for Kubernetes control-plane services and platform controllers/operators; application workloads are placed on workers. Required DaemonSets, such as Cilium and Istio components, still run on the nodes selected by their DaemonSet configuration.

### API VIP and service LoadBalancer addresses are separate

The project uses two distinct mechanisms for two different purposes:

- **kube-vip** provides the Kubernetes API endpoint VIP. It runs as a static Pod on every control-plane node and uses ARP mode with leader election. The active instance advertises the VIP. If that instance becomes unavailable, another kube-vip instance can acquire the lease and advertise the same address.
- **Cilium LoadBalancer IPAM and L2 announcements** allocate and advertise addresses for Kubernetes `LoadBalancer` services from a customer-reserved address pool.

The kube-vip address is not the Cilium service LoadBalancer pool. kube-vip is used for Kubernetes API access; Cilium handles service exposure on the customer network.

The configured VIP must be available on the selected interface and on a network where the control-plane nodes can participate in the required ARP announcements. Validate the VIP, interface, and Layer-2 network with the infrastructure administrator before deployment.

### Network and traffic responsibilities

- **Cilium** provides pod networking, eBPF-based service handling, kube-proxy replacement, and Kubernetes `LoadBalancer` IP allocation. The kubeadm configuration skips the kube-proxy addon, and Cilium is configured with `kubeProxyReplacement: true`. L2 announcements advertise allocated service addresses on the customer network.
- **Istio Ambient Mesh** is optional and disabled by default (`mesh.enabled: false`). When enabled, it provides the east-west service-mesh data plane using `ztunnel`. The current implementation uses the Ambient L4 data plane; it does not claim to provide L7 waypoint functionality.
- **Apache APISIX** provides the north-south gateway and exposes applications through Kubernetes Gateway API resources such as `Gateway` and `HTTPRoute`.
- **APISIX etcd** is a separate etcd cluster managed by an etcd operator. It is not the Kubernetes control-plane etcd cluster.

When mesh is enabled, APISIX and its Gateway API controller are enrolled in Ambient Mesh, and application namespaces/workloads should also be enrolled when mesh controls are required. When both sides participate in the mesh, APISIX-to-workload traffic can be governed by the Ambient data plane and applicable policies. When mesh is disabled, APISIX routes directly to workloads without Ambient controls.

---

## 🧰 Technology stack

| Area | Technology |
|---|---|
| Host and cluster automation | Ansible |
| Kubernetes bootstrap and lifecycle | Kubernetes, kubeadm |
| API VIP and failover | kube-vip, ARP mode, leader election |
| Container runtime | containerd, runc |
| Container tooling | nerdctl, crictl |
| Kubernetes networking | Cilium |
| Service mesh (optional) | Istio Ambient Mesh, ztunnel, Istio CNI |
| Gateway and ingress | Apache APISIX, Kubernetes Gateway API |
| APISIX state store | Dedicated etcd cluster, etcd operator |
| Package and release orchestration | Helm, Helmfile |
| Declarative resource configuration | Kustomize |
| Post-deployment provisioning | OpenTofu |
| Local persistent volumes | Local Path Provisioner |
| Secret encryption for deployment inputs | Mozilla SOPS, age |
| Runtime threat detection (optional profile) | Falco |
| Log forwarding (optional profile) | Fluent Bit, Falco Sidekick |
| Log destination (optional profile) | AxoSyslog (demonstration configuration) |
| IAM database (optional profile) | CloudNativePG, PostgreSQL, PgBouncer |
| Identity and access management (optional profile) | Keycloak |
| Cluster CLI | kubectl, k9s |

Versions are maintained in Ansible variables, artifact definitions, image references, Helmfile releases, and chart values. Consult those files for the exact versions used by a particular repository revision.

---

## 🔄 High availability and cluster lifecycle

### Control plane

The implementation supports multiple control-plane nodes. The number of managers is configured through the Ansible inventory; the reference deployment has been tested with three control-plane nodes. The Ansible workflow:

1. Configures Kubernetes API security settings and the kube-vip static Pod on control-plane nodes.
2. Initializes the first manager.
3. Joins subsequent managers sequentially through the API VIP.
4. Joins workers through the same API VIP.

Both control-plane and worker `kubeadm` join operations use the VIP as the stable Kubernetes API endpoint. The VIP is also configured as the cluster's `controlPlaneEndpoint`; node-specific addresses remain associated with their respective hosts.

Kubernetes etcd uses the kubeadm **stacked etcd** topology, with an etcd member on each control-plane node. This is separate from the etcd cluster used by APISIX.

The implementation has been tested both with an initial multi-control-plane deployment and with adding a control-plane node to an existing cluster. Worker membership can be extended by adding hosts to the inventory and running the cluster playbook.

### kube-vip behavior

Each control-plane node runs kube-vip as a static Pod. ARP mode and leader election ensure that only the current leader advertises the API VIP. When the current leader becomes unavailable, another participating instance can acquire the lease and take over advertisement of the VIP.

The VIP is for the Kubernetes API only. It does not provide application ingress or replace Cilium's `LoadBalancer` implementation.

### Redeployment behavior

The Ansible tasks include checks intended to avoid reinitializing an already initialized control plane or rejoining nodes that already have their kubelet configuration. Helmfile reconciles the selected platform release groups. These behaviors support repeatable execution for the deployment paths covered by the checks.

Repeatability should not be interpreted as a guarantee that every upgrade, rollback, configuration change, or partial-failure recovery is automatically safe. Validate changes and recovery procedures in a representative environment before applying them to important workloads.

---

## 📦 Air-gapped deployment model

Deployment has two distinct phases.

### 1. Online preparation

Run the online preparation playbook on a connected host with access to the required upstream package repositories, chart repositories, and container registries:

```bash
cd ansible
ansible-playbook -i inventory.yml online.yml
```

The preparation workflow retrieves and prepares the dependencies required by the selected project configuration, including:

- Ubuntu APT packages used for offline host setup.
- Supporting binaries, tools, and system services.
- Container images.
- Helm charts and chart-related configuration.
- OpenTofu providers used by the IAM modules.
- Supporting configuration and security artifacts, including kube-vip, SOPS, and age dependencies.

Container images are retrieved using their configured SHA-256 digests, verified during the online preparation phase, tagged with the expected image references, and archived for offline import. The workflow does not require an internal image registry in the disconnected environment; images are imported directly into containerd on the target nodes using `nerdctl`.

The archive task archives every immediate subdirectory under the configured download root and also archives the project `helm/`, `kustomize/`, and `tofu/` directories. Because the generated `sec/` directory sits under that root, the export bundle includes the age identity, SOPS configuration, and encrypted secrets file. The same archive includes the local APT repository signing key directory. Treat the bundle as sensitive material.

### 2. Transfer and offline installation

Transfer the generated bundle into the isolated environment using the customer's approved process, such as removable media or another controlled transfer mechanism. The transfer mechanism itself is outside the scope of this repository.

The required artifact bundle must be made available at the configured import path on every cluster node. The path is configurable, but it must be consistent with the Ansible configuration. Each node unpacks and uses its local copy of the artifacts; images are imported into that node's containerd image store.

The current bundle includes a `sec/` archive. If the customer's process requires secret material to be staged only on control-plane nodes, separate `sec/` from the general bundle and distribute it selectively. The playbook's unarchive task extracts every `*.tgz` found in the import path on each node, so placing the full bundle on workers also places the secret inputs there.

Ansible can run on either:

- A control-plane node, or
- A separate management VM/server in the isolated environment.

The Ansible execution host needs SSH connectivity to all target nodes. The target nodes need network connectivity to one another on the ports required by Kubernetes and the deployed platform services. No internet access is required during the offline installation phase.

Run the cluster deployment playbook with the `init` tag to reconcile the core platform:

```bash
cd ansible
ansible-playbook -i inventory.yml cluster.yml --tags init
```

The playbook configures common node foundations, installs container runtime and Kubernetes components, initializes or joins the control plane and workers, applies the cluster security configuration, and deploys the selected platform releases through Kustomize, Helmfile, and, for the IAM profile, targeted OpenTofu modules.

### Optional application-infrastructure profiles

The core platform releases are networking, storage, and gateway. Core platform tasks are tagged `never` plus `init`, so they are skipped by default and are reconciled when the `init` tag is selected. The host and cluster lifecycle plays are tagged `always`, so they still run when a profile tag is supplied.

```bash
cd ansible
# Core platform (networking, storage, gateway)
ansible-playbook -i inventory.yml cluster.yml --tags init

# Core platform plus observability (Fluent Bit, Falco, Falco Sidekick, AxoSyslog)
ansible-playbook -i inventory.yml cluster.yml --tags init,observability

# Core platform plus IAM (CloudNativePG PostgreSQL, Keycloak)
ansible-playbook -i inventory.yml cluster.yml --tags init,iam

# Core platform plus both profiles
ansible-playbook -i inventory.yml cluster.yml --tags init,observability,iam
```

Profile tasks are tagged `never` plus their profile name, so they are skipped unless explicitly requested. Selecting only a profile tag runs that profile and the `always` lifecycle stages, but does not reconcile the core platform releases; include `init` when reconciling the complete platform. Running `cluster.yml` without tags applies the lifecycle stages but skips the platform release tasks.

Core networking and storage are reconciled through `helm/helmfile.yml`; gateway is reconciled separately through `helm/releases/20-gateway.yml`, followed by optional mesh authorization policies and Gateway API resources. Observability and IAM use their own release files (`30-observability.yml`, `34-iam-db.yml`, and `35-iam.yml`).

The IAM profile also applies the OpenTofu modules independently with targeted applies (`module.keycloak_postgres` and `module.keycloak`). The root OpenTofu configuration is used for provider initialization and the airgapped provider cache, not for applying all modules at once.

### Deployment workflow

```mermaid
flowchart TD
    A["Connected preparation host"] --> B["Run ansible/online.yml"]
    B --> C["Download packages, binaries, services, images, charts, providers and project configuration"]
    C --> D["Verify image digests and assemble export bundle"]
    D --> E["Customer-managed transfer into isolated environment"]
    E --> F["Stage the bundle and secret inputs on the target nodes"]
    F --> G["Run ansible/cluster.yml --tags init from manager or management host"]
    G --> H["Prepare hosts and install containerd / Kubernetes"]
    H --> I["Initialize first manager; join managers and workers through API VIP"]
    I --> J["Deploy selected platform releases with Helmfile, Kustomize, and OpenTofu"]
    J --> K["Application-ready Kubernetes platform"]
```

### Artifact integrity

Image digests are verified during online preparation. The current workflow does not generate a separate checksum manifest for the exported transfer bundle. The bundle also contains the `sec/` directory and the local APT repository signing key directory; protect it accordingly. Use the customer's approved integrity-verification process for the bundle itself when required.

---

## ✅ Prerequisites

### Operating system and automation

- **Ubuntu 24.04 LTS** on all target cluster nodes. This is a hard requirement for the current implementation because operating-system package installation and updates use the prepared offline APT artifacts.
- **Ansible** with the `ansible.posix` collection on the execution host. The execution host may be one of the control-plane nodes or a separate management machine.
- SSH access with the required privilege-escalation permissions from the Ansible execution host to all cluster nodes.

### Infrastructure and network

The customer or infrastructure administrator must provide:

- One or more control-plane nodes. Three control-plane nodes have been tested.
- One or more worker nodes. Worker membership can be extended through inventory.
- Network connectivity between nodes on the ports required by Kubernetes and the deployed platform components.
- Node IP addresses, interface details, and SSH access information.
- A reserved Kubernetes API VIP on a suitable network for kube-vip ARP announcements.
- Non-overlapping Pod and Service CIDR allocations.
- A customer-reserved address range for Cilium `LoadBalancer` services, including the APISIX gateway addresses.
- Node-local storage capacity for Local Path Provisioner. It backs the APISIX etcd volumes, the AxoSyslog aggregator volume when the observability profile is enabled, and the PostgreSQL volumes when the IAM profile is enabled.

The current implementation has been tested on virtual machines. It is designed not to depend on a specific hypervisor, but deployments on physical servers or other environments should be validated.

### Network interface model

The project supports both single-NIC and dual-NIC node layouts:

- In a **dual-NIC** environment, the administrator configures the interfaces and addresses for administration and internal cluster communication. The internal node addresses are used where cluster-to-cluster communication is required; the API VIP is bound to the interface selected for kube-vip.
- In a **single-NIC** environment, the same interface can be configured for administrative access and cluster communication.

Interface names and IP addresses are environment-specific. Do not copy the example interface names or IP addresses from the repository into another environment without validating them.

---

## ⚙️ Configuration

Environment-specific settings are maintained in the Ansible inventory, `ansible/group_vars/all/main.yml`, and `ansible/group_vars/initial_manager/crds.yml`, while pinned artifact versions, checksums, and digests are defined in `ansible/vars/artifacts.yml`. Update the inventory and group variables for each customer environment rather than treating lab values as universal defaults. Optional IAM realm and administrative-user settings are defined in `tofu/variables.tf`.

At a minimum, review:

| Configuration area | Responsibility |
|---|---|
| Inventory hosts and groups | Define the initial manager, joining managers, workers, and Ansible connection details |
| Node addresses | Set management and internal addresses supplied by the infrastructure administrator |
| Network interfaces | Select interfaces for node communication, Cilium, and the kube-vip API VIP |
| Control-plane membership | Define the initial manager and the additional managers to join |
| API endpoint | Set the API VIP, interface, and API port |
| Pod CIDR | Choose a non-overlapping pod address range |
| Service CIDR | Choose a non-overlapping Kubernetes Service address range |
| Cilium LoadBalancer pool | Set the customer-reserved service address range |
| Service mesh | Enable or disable the optional Istio Ambient Mesh with `mesh.enabled` |
| Gateway | Set the Gateway API domain and APISIX LoadBalancer addresses; keep them inside the Cilium pool |
| IAM profile | Set IAM passwords through SOPS templates and optional realm/user values in `tofu/variables.tf` |
| Storage node | Select the worker used for local-path storage |
| Artifact paths | Configure where the bundle is imported, extracted, and used |
| Secret paths | Configure the staged SOPS/age inputs required during cluster initialization and manager joins |

### Inventory structure

The inventory separates the initial control-plane node from managers that join it, and keeps worker membership independently configurable. A simplified example is:

```yaml
all:
  children:
    machines:
      children:
        cluster:
          children:
            managers:
              children:
                initial_manager:
                  hosts:
                    manager0:
                      ansible_host: <management-address>
                      internal_ip: <node-address>
                joining_managers:
                  hosts:
                    manager1:
                      ansible_host: <management-address>
                      internal_ip: <node-address>
                    manager2:
                      ansible_host: <management-address>
                      internal_ip: <node-address>
            workers:
              hosts:
                worker1:
                  ansible_host: <management-address>
                  internal_ip: <node-address>
                  node_type: storage
                worker2:
                  ansible_host: <management-address>
                  internal_ip: <node-address>
```

This is a structural example, not a complete inventory. Add or remove manager and worker hosts according to the target topology. Keep credentials out of the tracked inventory; use SSH keys, Ansible Vault, or an approved credential-injection method.

### Important group variables

The following values are examples of the settings that must be reviewed in `ansible/group_vars/all/main.yml`:

```yaml
cluster:
  api_server:
    vip: <customer-reserved-api-vip>
    interface: <interface-for-api-vip>
    port: 6443
  networking:
    pod_cidr: <non-overlapping-pod-cidr>
    service_cidr: <non-overlapping-service-cidr>

cilium:
  load_balancer:
    pool:
      start: <reserved-service-ip-start>
      stop: <reserved-service-ip-end>

mesh:
  enabled: false

gateway:
  admin:
    direct_ip_access: <apisix-admin-ip>
  service:
    ip: <apisix-service-ip>
  domain: <platform-domain>
```

The configured VIP is used as the stable API endpoint by kubeadm and by Cilium. Both worker and additional control-plane nodes join through this endpoint. Certificate SAN configuration includes the control-plane node addresses and API VIP.

The Cilium LoadBalancer pool must use addresses reserved for Kubernetes services on the customer network. Do not reuse the API VIP or addresses already allocated to other infrastructure services. The APISIX gateway and admin addresses configured under `gateway` must also be available in that pool.

---

## 🚀 Deployment

The expected deployment sequence is:

1. Prepare the connected online host and run `ansible/online.yml`.
2. Transfer the exported artifacts into the isolated environment.
3. Place the artifact bundle on every target node at the configured import location.
4. Ensure the generated `sec/` material (age identity, SOPS configuration, and encrypted secrets file) is available on every control-plane node using the customer's approved process. If `sec/` is separated from the general bundle, distribute it only to the control-plane nodes.
5. Review inventory and defaults for the target environment.
6. Run `ansible/cluster.yml --tags init` from the selected Ansible execution host. Add profile tags when the optional observability or IAM profiles are required, and set `mesh.enabled` before deployment when the optional mesh is required.
7. Validate node readiness and platform releases.

The cluster playbook imports the following stages:

1. Common configuration for all cluster nodes.
2. Manager/control-plane configuration.
3. Worker configuration and cluster joining.
4. Platform runtime/deployment tasks.

The common node stage prepares the host, unpacks artifacts, configures local package installation, and installs the container runtime and Kubernetes components. The manager stage installs the required cluster tooling and initializes or joins Kubernetes. The worker stage joins worker nodes. The platform deployment stage applies Kustomize manifests, runs Helmfile for the selected release groups, and, for the IAM profile, applies targeted OpenTofu modules through temporary port-forwards.

Ansible sequences the platform stages and IAM provisioning. Helmfile owns chart dependency and release ordering within each release group.

---

## 🧩 Platform components

### Cilium

Cilium provides the Kubernetes CNI and eBPF-based service handling. The current configuration includes:

- Cluster-pool IPv4 IPAM using the configured Pod CIDR.
- kube-proxy replacement enabled; kubeadm skips the kube-proxy addon.
- L2 announcements.
- A `CiliumLoadBalancerIPPool` rendered from the configured customer address range.
- Explicit device and direct-routing interface configuration.

Cilium is responsible for Kubernetes service `LoadBalancer` address allocation. The address pool must be reserved by the customer. Cilium Network Policies are not currently configured by this project.

### Istio Ambient Mesh

Istio Ambient Mesh is optional and disabled by default (`mesh.enabled: false`). When enabled, it is deployed using Ambient Mesh components, including `istiod`, `ztunnel`, and the Istio CNI integration.

Ambient Mesh provides the east-west workload traffic foundation. The current implementation uses the ztunnel L4 data plane. Application namespaces must be enrolled to receive the intended mesh behavior and policy enforcement. The platform provides the mesh foundation; application teams remain responsible for application-specific policy requirements in coordination with the platform operator.

When mesh is enabled, APISIX and its Gateway API controller are also enrolled in the mesh, and application workloads that require mesh-level controls should be enrolled as well. Workloads outside the mesh do not receive those mesh controls. When mesh is disabled, APISIX routes directly to workloads without Ambient enforcement.

### Apache APISIX and Gateway API

APISIX provides the north-south gateway layer. Kubernetes Gateway API resources define gateway and route configuration, including host-based application exposure.

The APISIX deployment uses a separately managed etcd cluster. The repository includes a custom Helm chart for the etcd cluster, Helmfile release definitions for the etcd operator and APISIX components, and Kustomize resources for the APISIX namespaces, Gateway API objects, and optional mesh authorization policies. The etcd operator manages the APISIX etcd cluster, and a CronJob deployed with the etcd cluster chart handles scheduled snapshots.

When mesh is enabled, APISIX and its controller are enrolled in Ambient Mesh. When application workloads are also enrolled, gateway-to-workload traffic can pass through the intended mesh data plane and applicable policies. Direct routing to workloads outside the mesh bypasses those controls.

### Storage

The platform deploys Local Path Provisioner as a basic node-local persistent-volume option. The designated storage worker and local storage path are configurable. `worker1` is only the current test-lab choice, not a fixed requirement. The provisioner supplies the `local-path` storage class used by the APISIX etcd cluster, the AxoSyslog aggregator when the observability profile is enabled, and the PostgreSQL cluster when the IAM profile is enabled.

Local Path Provisioner is not distributed storage. It does not provide replication, shared storage across nodes, or a complete backup and disaster-recovery solution. Customers must provide an appropriate storage architecture and define their own backup, snapshot, retention, and recovery policies for important data.

### IAM profile

The optional `iam` profile deploys CloudNativePG and a single-instance PostgreSQL cluster with a PgBouncer pooler, followed by Keycloak. The PostgreSQL cluster uses the `local-path` storage class. Keycloak is exposed through APISIX at `keycloak.<gateway.domain>`.

OpenTofu provisions the Keycloak database, role, schema, and grants, then creates a `platform` realm with an administrative group, an administrative role composed of the built-in `realm-admin` role, and an administrative user. The realm, group, role, user, and related values can be adjusted in `tofu/variables.tf`.

The IAM profile is a reference configuration, not a highly available database or identity deployment. PostgreSQL runs as a single instance and Keycloak runs as a single replica in the current configuration. Production use requires sizing, high availability, backup and restore, and identity lifecycle planning appropriate to the environment.

### Kubernetes security baseline

The current baseline includes:

- Kubernetes API audit logging.
- Kubernetes API encryption at rest for Kubernetes Secrets.
- SOPS/age-encrypted deployment inputs, decrypted at runtime by Ansible.
- Optional observability profile: Falco runtime detection using upstream rules.
- Optional Istio Ambient Mesh as the foundation for workload traffic controls.

These capabilities are a baseline, not a complete security program. Review policies, encryption-key handling, RBAC, network controls, mesh policies, and operational procedures against the requirements of each target environment.

---

## 🔐 Secrets and security

### SOPS and age

The project uses Mozilla SOPS with age to protect centralized deployment secret values.

The online preparation workflow creates the age identity if it does not exist, writes the SOPS configuration, and generates and encrypts the secrets file on the first run. Existing encrypted secrets are reused; remove the file deliberately to regenerate it. Ansible decrypts the required values at runtime into memory and passes them to the deployment tasks without creating a separate plaintext decrypted values file for the general workflow.

The encrypted values include:

- The Kubernetes API encryption-at-rest key.
- The APISIX admin credential.
- The PostgreSQL superuser and Keycloak database passwords.
- The Keycloak bootstrap administrator and realm administrator passwords.

The required secret inputs must be available to the control-plane nodes when they are initialized or joined.

### Secret transport and lifecycle

Transporting the generated age identity, SOPS configuration, and encrypted secrets file into the air-gapped environment is **customer-managed and outside the scope of this repository**. The current archive task includes the generated `sec/` directory and the local APT repository signing key directory in the export bundle. If the bundle is distributed to all nodes, the secret inputs are extracted there as well; separate `sec/` when a control-plane-only distribution is required. The customer can use an approved transfer mechanism appropriate for the environment.

The inputs must be placed at the configured security path on every control-plane node. Ansible decrypts them into runtime facts and does not remove the age identity, SOPS configuration, or encrypted secrets file after the run. The IAM tasks also render Kubernetes Secret manifests into the initial manager's Kustomize staging directory (`/opt/kustomize/iam/...`); those manifests contain plaintext secret data and must be protected accordingly.

The Kubernetes API encryption-at-rest configuration and its active encryption key must remain protected on the control-plane nodes because the API server continues to use them to read and write encrypted data.

Do not commit age private keys, plaintext secrets, credentials, API keys, or encryption keys to Git. Protect any required transfer copies and remove them according to the customer's security procedures.

### Security notes

Before deploying or publishing a fork of this repository:

1. Keep credentials and secret material out of tracked defaults and inventory files. Use SSH keys, Ansible Vault, SOPS/age, or an approved secret-injection mechanism as appropriate.
2. Treat credentials or keys that have ever been committed to a public repository as exposed. Rotate or replace them and remove the sensitive material from Git history where appropriate.
3. Restrict administrative interfaces, including the APISIX Admin API, to explicitly trusted management sources.
4. Review Kubernetes audit policy, encryption-at-rest key management, RBAC, mesh policies, and Falco rules for the target environment.
5. Verify the provenance and integrity of artifacts and transferred archives according to the customer's supply-chain security requirements.
6. Define a secure lifecycle for the Kubernetes encryption-at-rest key. Loss of the active key can make previously encrypted Kubernetes data unreadable.
7. When rotating the Keycloak database or realm administrator password, update the SOPS-encrypted value and increment the corresponding OpenTofu password-version variable (`keycloak_password_version` or `keycloak_admin_password_version`) so the module updates the managed credential.

---

## 📊 Logging and observability

The optional observability profile deploys the current logging and runtime-event forwarding path:

- **Falco** for runtime threat detection using upstream rules.
- **Fluent Bit** for log forwarding.
- **Falco Sidekick** for Falco event forwarding.
- **AxoSyslog** as the configured syslog destination.

Falco, Fluent Bit, Falco Sidekick, and AxoSyslog are not part of the core platform release. Enable the profile with `--tags init,observability`.

AxoSyslog is a demonstration destination used to show the forwarding pipeline. It can be replaced with another supported backend, such as a Loki-based destination, by adapting the relevant configuration.

The repository does not currently provide a complete metrics and observability stack. Metrics collection, dashboards, and alerting are outside the current implementation scope.

---

## 🤝 Application team responsibilities

The platform provides shared infrastructure capabilities so application teams can focus on their workloads.

| Platform responsibilities | Application team responsibilities |
|---|---|
| Kubernetes cluster foundation and API endpoint | Application Helm charts and manifests |
| Cluster networking and service IP allocation | Application databases and data services (the IAM PostgreSQL is dedicated to Keycloak) |
| Optional Ambient Mesh foundation | Application namespace enrollment and application-specific mesh policies |
| APISIX/Gateway API foundation | Application routes and exposure requirements |
| Basic local-path storage capability | Application data persistence requirements |
| Optional IAM foundation (PostgreSQL, Keycloak) | Application identity integration and realm/client configuration |
| Baseline audit and encryption at rest; optional Falco runtime security | Application-specific security configuration and secret lifecycle |
| Optional shared log/event forwarding foundation | Application monitoring configuration and lifecycle |

The customer remains responsible for the underlying infrastructure, network, storage capacity, and infrastructure-level backup and recovery strategy.

---

## 🗂️ Repository layout

The following is an abbreviated view of the current repository structure:

```text
.
├── ansible/
│   ├── cluster.yml
│   ├── online.yml
│   ├── inventory.yml
│   ├── group_vars/
│   │   ├── all/
│   │   └── initial_manager/
│   ├── handlers/
│   ├── playbooks/
│   ├── tasks/
│   │   ├── 00-downloads/
│   │   ├── 10-foundations/
│   │   ├── 11-secrets/
│   │   ├── 20-cri/
│   │   ├── 30-k8s/
│   │   │   ├── 00-install/
│   │   │   ├── 01-cli/
│   │   │   ├── 02-security/
│   │   │   ├── 03-utils/
│   │   │   └── 10-initialize/
│   │   └── 40-platform/
│   ├── templates/
│   └── vars/
├── helm/
│   ├── charts/
│   ├── releases/
│   ├── values/
│   └── helmfile.yml
├── kustomize/
│   ├── apisix/
│   ├── cilium/
│   ├── coredns/
│   └── iam/
├── tofu/
│   ├── modules/
│   │   └── iam/
│   │       ├── keycloak/
│   │       └── postgres/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── versions.tf
├── assets/
└── LICENSE
```

### `ansible/`

Contains the online artifact-preparation workflow and offline host/Kubernetes deployment automation.

- `online.yml` prepares dependencies on a connected host.
- `cluster.yml` is the offline cluster deployment entry point.
- `playbooks/` defines stage playbooks (`online.yml`, `common.yml`, `manager.yml`, `worker.yml`, and `platform.yml`).
- `tasks/00-downloads/` retrieves APT packages, binaries, systemd unit files, images, charts, and OpenTofu providers, and creates the export bundle.
- `tasks/10-foundations/` prepares the host and local package installation.
- `tasks/11-secrets/` handles the SOPS/age secret preparation and runtime secret-decryption workflow.
- `tasks/20-cri/` installs and configures container runtime components and imports container images.
- `tasks/30-k8s/` installs Kubernetes node binaries and operator CLI tooling, configures kube-vip, initializes the first control plane, joins additional managers and workers, applies Kubernetes API security configuration, configures CoreDNS, and stages the project Helm, Kustomize, and OpenTofu directories, chart archives, and provider mirror.
- `tasks/40-platform/` stages the Cilium, APISIX, and IAM Kustomize manifests, invokes Helmfile for platform release reconciliation, applies Kustomize resources, and applies targeted OpenTofu modules for the IAM profile.
- `group_vars/all/` contains customizable environment settings automatically loaded for all inventory hosts.
- `group_vars/initial_manager/` contains CRD and Kustomize rendering inputs for Cilium, APISIX, and Gateway API resources.
- `vars/artifacts.yml` contains the pinned artifact catalog (versions, URLs, SHA-256 checksums, container image digests, Helm chart references, and OpenTofu packages).
- `templates/` contains generated configuration templates, including kubeadm and Helmfile environment configurations, plus CRD/Kustomize manifests under `templates/crds/`.

### `helm/`

Contains Helmfile release definitions, custom charts, and component values.

- `helmfile.yml` reconciles the core networking and storage releases.
- `releases/` defines the platform release groups and their dependencies (`00-networking.yml.gotmpl`, `10-storage.yml`, `20-gateway.yml`, `30-observability.yml`, `34-iam-db.yml`, and `35-iam.yml`).
- `charts/` contains project-specific charts for the APISIX etcd cluster, Local Path Provisioner, and Cilium LoadBalancer configuration.
- `values/` contains component configuration and environment-specific templates organized by stage (`networking/`, `storage/`, `gateway/`, `observability/`, and `iam/`).

When their tags are selected, Ansible invokes the core networking/storage, gateway, observability, and IAM release groups in sequence. Helmfile owns chart dependency and release ordering within each group.

### `kustomize/`

Contains Kustomize resources applied by Ansible for platform configuration.

- `cilium/` holds the kustomization for the generated `CiliumLoadBalancerIPPool` and `CiliumL2AnnouncementPolicy` manifests.
- `coredns/` contains patches applied to the live CoreDNS ConfigMap and Deployment exported during initialization.
- `apisix/` holds kustomizations for the generated namespace, Gateway API, and optional mesh `AuthorizationPolicy` manifests.
- `iam/` holds kustomizations and the namespace for the generated IAM Secret manifests.

Some manifests are rendered from templates in `ansible/templates/crds/` into the staging directories before `kubectl apply -k`.

### `tofu/`

Contains the OpenTofu root configuration and IAM modules.

- The root configuration initializes providers and supports the air-gapped provider cache; it is not applied as a single deployment.
- `modules/iam/postgres` provisions the Keycloak database, role, schema, and grants.
- `modules/iam/keycloak` provisions the platform realm, administrative group, role, and user.
- The IAM profile applies each module with a targeted apply through temporary port-forwards.

`assets/` contains the architecture overview image referenced by this README.

---

## 🧪 Validation

After deployment, the following Kubernetes commands provide a basic manual starting point for checking cluster state:

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get --raw='/readyz?verbose'
```

For the platform components, inspect the relevant namespaces and resources, for example:

```bash
kubectl get pods -n kube-system -o wide
kubectl get pods -n apisix-ingress -o wide
kubectl get pods -n apisix-etcd -o wide
kubectl get gatewayclass
kubectl get gateways -A
kubectl get httproute -A
kubectl get ciliumloadbalancerippools
kubectl get pvc -A
```

When the optional components are enabled, also inspect their namespaces:

```bash
# Mesh enabled
kubectl get pods -n istio-system -o wide

# Observability profile enabled
kubectl get pods -n falco -o wide
kubectl get pods -n fluent -o wide
kubectl get pods -n axosyslog -o wide

# IAM profile enabled
kubectl get pods -n iam -o wide
kubectl get clusters.postgresql.cnpg.io -n iam
```

These are operator checks, not a claim that the repository includes a separate automated acceptance-test suite. Validate VIP failover, service IP reachability, mesh enrollment when enabled, gateway routing, storage behavior, IAM provisioning when enabled, and log delivery in the target network before onboarding application workloads.

---

## ⚠️ Limitations and operational considerations

The following limitations are important when evaluating or adapting this project:

- **Infrastructure provisioning is out of scope:** VM/server creation, hypervisor configuration, network allocation, and physical infrastructure lifecycle are customer responsibilities.
- **Ubuntu baseline:** Ubuntu 24.04 is the supported OS baseline for the current offline package workflow.
- **VM testing:** the current implementation has been tested on virtual machines; other infrastructure types require validation.
- **Customer-managed transfer:** transfer of the artifact bundle and SOPS/age secret material into the isolated environment is not automated by this project. The current bundle includes the `sec/` directory and the local APT repository signing key directory, so distribute it according to the intended trust boundary. The age identity, SOPS configuration, and encrypted secrets file are not removed automatically after deployment.
- **Optional profiles:** Istio Ambient Mesh is disabled by default and is enabled with `mesh.enabled`. The observability and IAM profiles are not deployed by default and must be selected with Ansible tags.
- **Cilium Network Policies:** Cilium network policies are not currently configured by the project.
- **Ambient L4 scope:** when enabled, the current Istio Ambient configuration uses ztunnel for L4 traffic handling; do not assume L7 waypoint features are deployed.
- **IAM reference configuration:** PostgreSQL runs as a single CloudNativePG instance with a PgBouncer pooler, and Keycloak runs as a single replica. This is not a highly available identity platform; sizing, backups, and production hardening are customer responsibilities.
- **Local storage only:** Local Path Provisioner is node-local and is not a distributed or replicated storage system.
- **No complete observability stack:** the observability profile provides log and event forwarding, not metrics collection, dashboards, or alerting.
- **No full application lifecycle:** application charts, databases, application-specific secrets, routes, and workload lifecycle remain application-team responsibilities.
- **Environment-specific validation:** network ranges, ports, interface names, VIP reachability, security policy, storage behavior, and upstream artifact availability must be validated for each customer environment.

---

## 🗺️ Roadmap

Potential areas for future development include:

- Metrics collection, dashboards, and alerting integration.
- Export-bundle checksums and a documented offline transfer-verification workflow.
- Expanded storage integrations and documented backup/recovery patterns.
- High-availability IAM (PostgreSQL and Keycloak) and automated backup/restore workflows.
- Additional automated validation and testing across different on-premises network and virtualization environments.
- Further security hardening and key-lifecycle automation.

These are planned or potential improvements, not claims about currently implemented functionality.

---

## 📄 License

See [LICENSE](LICENSE) for the license governing this project.
