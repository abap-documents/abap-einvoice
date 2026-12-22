// Keep the absolute floor as well as the fraction when the suite changes.
export function meetsBaseline(same, total, record) {
  if (![same, total, record.same, record.of].every(Number.isSafeInteger)
      || record.of <= 0 || record.same < 0 || record.same > record.of
      || same < 0 || same > total || total <= 0) {
    throw new Error('Invalid verdict counts or baseline');
  }
  return same >= record.same && same * record.of >= record.same * total;
}
