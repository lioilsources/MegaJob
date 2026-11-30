import { describe, expect, it } from 'vitest';
import { buildTree, flatten, moves } from './outline';

const nodes = [
	{ id: 'c', position: 1, title: 'Instalace' },
	{ id: 'a', position: 0, title: 'Bourání' },
	{ id: 'c2', parent_id: 'c', position: 1, title: 'Odpady' },
	{ id: 'c1', parent_id: 'c', position: 0, title: 'Voda' },
	{ id: 'd', position: 2, title: 'Obklady' }
];

describe('outline tree', () => {
	it('orders siblings and reads depth-first', () => {
		const flat = flatten(buildTree(nodes));
		expect(flat.map((n) => `${n.depth}:${n.title}`)).toEqual([
			'0:Bourání',
			'0:Instalace',
			'1:Voda',
			'1:Odpady',
			'0:Obklady'
		]);
	});

	it('keeps nodes with an invisible parent as roots', () => {
		const lead = buildTree([{ id: 'c1', parent_id: 'c', position: 0 }]);
		expect(lead.map((n) => n.id)).toEqual(['c1']);
	});

	it('offers moves that match the api', () => {
		const tree = buildTree(nodes);
		expect(moves(tree, 'a')).toEqual({ down: { parent_id: undefined, position: 1 } });
		expect(moves(tree, 'd')).toEqual({
			up: { parent_id: undefined, position: 1 },
			indent: { parent_id: 'c', position: 2 }
		});
		expect(moves(tree, 'c2')).toEqual({
			up: { parent_id: 'c', position: 0 },
			indent: { parent_id: 'c1', position: 0 },
			outdent: { parent_id: undefined, position: 2 }
		});
		expect(moves(tree, 'missing')).toEqual({});
	});
});
