/** The 3D objects that stand beside headlines. Their pictures are in public/objects. */
export const plates = ['agents', 'platform', 'search', 'llm-serving', 'gpu', 'racks', 'network', 'pages'] as const;
export type Plate = (typeof plates)[number];
