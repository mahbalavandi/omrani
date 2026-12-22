const budgetBalancesViewSql = '''
CREATE VIEW budget_balances AS
SELECT
  a.project_id,
  p.title AS project_title,
  p.short_title AS project_short_title,
  a.resource_id,
  r.title AS resource_title,
  r.short_title AS resource_short_title,
  a.fasl_id,
  f.title AS fasl_title,
  f.short_title AS fasl_short_title,
  a.payment_type_id,
  pt.title AS payment_type_title,
  SUM(a.amount) AS total_allocated,
  COALESCE((
    SELECT SUM(di.amount)
    FROM document_items di
    WHERE di.project_id = a.project_id
      AND di.resource_id = a.resource_id
      AND di.fasl_id = a.fasl_id
      AND di.payment_type_id = a.payment_type_id
  ), 0) AS total_consumed,
  SUM(a.amount) - COALESCE((
    SELECT SUM(di.amount)
    FROM document_items di
    WHERE di.project_id = a.project_id
      AND di.resource_id = a.resource_id
      AND di.fasl_id = a.fasl_id
      AND di.payment_type_id = a.payment_type_id
  ), 0) AS remaining_balance
FROM allocations a
JOIN projects p ON a.project_id = p.id
JOIN resources r ON a.resource_id = r.id
JOIN fasls f ON a.fasl_id = f.id
JOIN payment_types pt ON a.payment_type_id = pt.id
GROUP BY a.project_id, a.resource_id, a.fasl_id, a.payment_type_id
''';

const workItemBalancesViewSql = '''
CREATE VIEW work_item_balances AS
SELECT
  w.id AS work_item_id,
  w.person_id,
  w.fiscal_year_id,
  fy.title AS fiscal_year_title,
  w.unit_signer_id,
  s.unit AS operating_unit,
  s.full_name AS unit_manager_name,
  p.full_name AS person_name,
  p.national_id,
  w.title,
  w.description,
  w.details_json,
  w.total_amount,
  COALESCE(SUM(di.amount), 0) AS paid_amount,
  w.total_amount - COALESCE(SUM(di.amount), 0) AS remaining_amount
FROM work_items w
JOIN persons p ON p.id = w.person_id
LEFT JOIN fiscal_years fy ON fy.id = w.fiscal_year_id
LEFT JOIN signers s ON s.id = w.unit_signer_id
LEFT JOIN document_items di ON di.work_item_id = w.id
GROUP BY w.id
''';
