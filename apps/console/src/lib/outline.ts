/** Outline helpers: the api returns a flat list, the console shows a tree. */

export interface FlatNode {
	id: string;
	parent_id?: string;
	position: number;
}

export type TreeNode<T extends FlatNode> = T & { depth: number; children: TreeNode<T>[] };

/** A move as the api takes it: new parent (absent = top level) and position. */
export interface Move {
	parent_id?: string;
	position: number;
}

/**
 * Builds the tree, siblings by position. A node whose parent is not in the
 * list (a crew lead sees only the delegated part) becomes a root.
 */
export function buildTree<T extends FlatNode>(nodes: T[]): TreeNode<T>[] {
	const byId = new Map<string, TreeNode<T>>();
	for (const n of nodes) byId.set(n.id, { ...n, depth: 0, children: [] });
	const roots: TreeNode<T>[] = [];
	for (const n of byId.values()) {
		const parent = n.parent_id ? byId.get(n.parent_id) : undefined;
		(parent ? parent.children : roots).push(n);
	}
	const sort = (list: TreeNode<T>[], depth: number) => {
		list.sort((a, b) => a.position - b.position);
		for (const n of list) {
			n.depth = depth;
			sort(n.children, depth + 1);
		}
	};
	sort(roots, 0);
	return roots;
}

/** Depth-first order, as the outline is read. */
export function flatten<T extends FlatNode>(tree: TreeNode<T>[]): TreeNode<T>[] {
	const out: TreeNode<T>[] = [];
	const walk = (list: TreeNode<T>[]) => {
		for (const n of list) {
			out.push(n);
			walk(n.children);
		}
	};
	walk(tree);
	return out;
}

/** The one-click moves of a node: up, down, into the previous sibling, out of the parent. */
export function moves<T extends FlatNode>(
	tree: TreeNode<T>[],
	id: string
): { up?: Move; down?: Move; indent?: Move; outdent?: Move } {
	const find = (
		list: TreeNode<T>[],
		parent?: TreeNode<T>,
		grand?: TreeNode<T>
	): { list: TreeNode<T>[]; parent?: TreeNode<T>; grand?: TreeNode<T> } | undefined => {
		for (const n of list) {
			if (n.id === id) return { list, parent, grand };
			const r = find(n.children, n, parent);
			if (r) return r;
		}
		return undefined;
	};
	const at = find(tree);
	if (!at) return {};
	const i = at.list.findIndex((n) => n.id === id);
	const pid = at.parent?.id;
	const out: { up?: Move; down?: Move; indent?: Move; outdent?: Move } = {};
	if (i > 0) {
		out.up = { parent_id: pid, position: i - 1 };
		const prev = at.list[i - 1];
		out.indent = { parent_id: prev.id, position: prev.children.length };
	}
	if (i < at.list.length - 1) out.down = { parent_id: pid, position: i + 1 };
	if (at.parent) {
		const parentIndex = (at.grand ? at.grand.children : tree).findIndex((n) => n.id === at.parent!.id);
		out.outdent = { parent_id: at.grand?.id, position: parentIndex + 1 };
	}
	return out;
}
