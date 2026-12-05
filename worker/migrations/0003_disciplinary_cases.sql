-- Disciplinary case register. This is separate from monetary fine_ledger:
-- registering a case never changes an employee balance.
CREATE TABLE IF NOT EXISTS disciplinary_cases (
  case_number INTEGER PRIMARY KEY,
  employee_id TEXT NOT NULL REFERENCES employees(id),
  subject TEXT NOT NULL,
  details TEXT NOT NULL,
  status TEXT NOT NULL,
  resolution TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT OR IGNORE INTO disciplinary_cases
  (case_number, employee_id, subject, details, status, resolution)
VALUES
  (34, 'emp-stepa', 'Штраф №34 — дело Стёпы',
   'Первоначальная жалоба Андрея на Стёпу. После проверки обвинение не подтвердилось.',
   'Оправдан', 'Стёпа оправдан. Дело закрыто; взыскание не применяется.'),
  (35, 'emp-andrey', 'Штраф №35 — ложные жалобы на Стёпу',
   'По сообщению руководителя, Андрей отправил ложные жалобы на Стёпу и ввёл компанию в заблуждение.',
   'Зафиксирован', 'Нарушение внесено в реестр. Размер взыскания не указан; баланс сотрудника не изменён.');
