export interface DocItem {
  title: string;
  href: string;
  description: string;
}

export interface DocGroup {
  label: string;
  items: DocItem[];
}

export const docsNav: DocGroup[] = [
  {
    label: 'Getting Started',
    items: [
      {
        title: 'Introduction & Architecture',
        href: '/docs',
        description: 'How Constellation scales queues locally first and spills overflow across clusters.',
      },
      {
        title: 'Quickstart & 3-Minute Demo',
        href: '/docs/quickstart',
        description: 'Install the CLI, connect two clusters, and watch live overflow in minutes.',
      },
    ],
  },
  {
    label: 'Core Capabilities',
    items: [
      {
        title: 'Autoscaling, GPUs & Scale-Down',
        href: '/docs/autoscaling-and-gpus',
        description: 'Completion-interval capacity learning, heterogeneous GPUs, graceful scale-down, and forecasting.',
      },
      {
        title: 'Redis Streams & RabbitMQ',
        href: '/docs/brokers',
        description: 'Broker configuration, TLS/auth, remote app auto-install, and RabbitMQ transfer.',
      },
      {
        title: 'Web UI & Hardware Telemetry',
        href: '/docs/observability',
        description: 'Live drag-and-drop topology, overflow explanations, and kernel CPU/RAM/GPU load.',
      },
      {
        title: 'Networking & Multi-Tenancy',
        href: '/docs/networking-and-security',
        description: 'Managed mesh.hyades.sh, self-hosted Headscale, mTLS, tenant ACLs, and control plane.',
      },
      {
        title: 'Benchmarks',
        href: '/docs/benchmarks',
        description: 'Fair multi-cluster overflow, graceful scale-down, and overhead measurements vs Tuned KEDA.',
      },
    ],
  },
  {
    label: 'Reference',
    items: [
      {
        title: 'Consumer CRD Reference',
        href: '/docs/consumer-crd',
        description: 'Complete spec, status, validation rules, and YAML examples for Consumer v1alpha1.',
      },
      {
        title: 'CLI Reference',
        href: '/docs/cli-reference',
        description: 'Every constellation subcommand, flag, environment variable, and current limit.',
      },
    ],
  },
];

export const flatDocs: DocItem[] = docsNav.flatMap((g) => g.items);

export function getPrevNext(currentPath: string) {
  const norm = currentPath.replace(/\/$/, '') || '/';
  const idx = flatDocs.findIndex((d) => d.href === norm);
  return {
    prev: idx > 0 ? flatDocs[idx - 1] : null,
    next: idx >= 0 && idx < flatDocs.length - 1 ? flatDocs[idx + 1] : null,
  };
}
