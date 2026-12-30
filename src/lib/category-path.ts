function ordinalSuffix(value: number): string {
	const tens = value % 100;
	if (tens >= 11 && tens <= 13) return 'th';
	return ['th', 'st', 'nd', 'rd'][value % 10] ?? 'th';
}

// The address of a category: /4th-powers/4-1-4/.
export function categoryPath(category: { id: string; exponent: number }): string {
	return `/${category.exponent}${ordinalSuffix(category.exponent)}-powers/${category.id}/`;
}
