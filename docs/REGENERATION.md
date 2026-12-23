# Проверка регенерации Witchery 0.5.43 — code audit + v0.3 target + A/B protocol
**Дата:** 23.12.2026. Статус: JAR повторно проверен, расчёт распределения выполнен; **runtime MC-клиент/сервер не запущен, игрового замера нет**. Это не бенчмарк in-game.

## Достоверный алгоритм
Публичный JAR: https://cdn.modrinth.com/data/LCO8KZvC/versions/hhxdBS3Y/witchery-0.5.43%2Bmc1.21.1.jar
SHA-256 8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1, совпадает с pack.lock.json. Повторный локальный анализ CFR следующих классов: VampireEvents.vampireTick/handleBloodHealing, VampireLeveling.bloodForLevel, BloodPoolHandler.decreaseBlood, VampireAfflictionEvent.BloodHealing. Не включать декомпиляцию в репозиторий. 
На каждом тике живого вампира после sun, hunger и возможной NeoVitae подпитки: eligibility blood >=75, health < maxHealth, health >0; случайный boolean 50%; публикует cancellable BloodHealing; если не отменён, списывает 75 и вызывает heal(1 HP). В самом healing нет условий ранга и combat. 1 HP = 0.5 сердца; 300 крови = 1 капля = 4 HP (два сердца), если все heal транзакции применены целиком. Если HP не хватает меньше 1, нативный фиксированный расход всё равно 75 (проверить реальное округление/другие hooks). При maxHP не расходует на healing; hunger/другие процессы могут расходовать отдельно. При <75 — не лечит. 
Рабочий порядок событий важен: native сначала обрабатывает голод (20 единиц за недостающую единицу food level до 19), а у empowered bloodstone pendant при NeoVitae каждые 20 тиков возможна подпитка. Другие моды могут отменить или изменить реальное лечение. 
На 20 TPS ожидаемый cadence при достатке крови и постоянном дефиците: 10 HP/s = 5 сердец/s, расход 750 blood/s = 2.5 капли/s, не гарантированное мгновенное значение. На 10 TPS ожидаемый темп вдвое ниже. 

## Естественный рост запаса (реальные значения bloodForLevel)
| Ранг | Blood cap | Капель | HP суммарно | Сердец суммарно |
|---|---:|---:|---:|---:|
| 1 | 900 | 3 | 12 | 6 |
| 2 | 1200 | 4 | 16 | 8 |
| 3 | 1500 | 5 | 20 | 10 |
| 4 | 1500 | 5 | 20 | 10 |
| 5 | 1800 | 6 | 24 | 12 |
| 6 | 2100 | 7 | 28 | 14 |
| 7 | 2400 | 8 | 32 | 16 |
| 8 | 2700 | 9 | 36 | 18 |
| 9 | 3000 | 10 | 40 | 20 |
| 10 | 3600 | 12 | 48 | 24 |
Суммарно за повторный полученный урон, не добавочные сердца/увеличение maxHealth. L10 имеет ×4 доступной крови L1; скорость одинаковая. Реальный maxHP читать с игрока, не полагать всегда 20.

## Числовое сравнение: точный вероятностный расчёт, не игровой замер
Для восстановления N целых HP при достатке крови: N успешных тиков, p=0.5, negative binomial. Среднее 2N ticks; вероятность завершения за t ticks = P(Binomial(t,0.5) >= N). Вычислено суммированием точного binomial CDF; без голода, внешнего урона, отмен/пополнения, с 20 TPS. 
| Задача | Blood | Native среднее | Native P05 / медиана / P95 | Экспериментальный детерминированный 1 HP / 2t |
|---|---:|---:|---|---:|
| +4 HP (2 сердца) | 300 | 0.40 s | 0.20 / 0.35 / 0.65 s | 0.40 s |
| +10 HP (5 сердец) | 750 | 1.00 s | 0.70 / 0.95 / 1.40 s | 1.00 s |
| 1→20 HP (+19 HP) | 1425 | 1.90 s | 1.45 / 1.85 / 2.45 s | 1.90 s |
Это не доказательство преимущества альтернативы: она предсказуемее в модели, но изменяет native event semantics, риск совместимости выше. Нативный вариант может быть быстрее отдельными сериями, а может медленнее. 

## Целевой дизайн v0.3 — равномерное пассивное лечение
Владелец уточнил: при полном HP healing не работает, при дефиците HP автоматически включается, кровь расходуется только на healing attempts при наличии ресурса. Рост скорости на 3/7/10; на 10-м ранге целевая скорость 5 сердец/s (10 HP/s при 20 TPS), то есть половина стандартной шкалы 20 HP в секунду. Это сохранение native среднего темпа максимального ранга, а не увеличение относительно оригинала. Реальный maxHealth может быть больше/меньше 20; не делать heal % от max; при 10 TPS wall time вдвое больше, без компенсационных burst.

Предварительная шкала — дискретный interval, 1 HP за импульс, одинаковый нативный расход 75. Параметры младших рангов — предложение для теста, а не подтверждённый баланс.
| Ранг | ticks/1 HP | HP/s | сердца/s | кровь/s | +5 сердец | +19 HP |
|---|---:|---:|---:|---:|---:|---:|
| 1–2 | 8 | 2.5 | 1.25 | 187.5 | 4.0 s | 7.6 s* |
| 3–6 | 4 | 5 | 2.5 | 375 | 2.0 s | 3.8 s |
| 7–9 | 3 | 6.6667 | 3.3333 | 500 | 1.5 s | 2.85 s |
| 10 | 2 | 10 | 5 | 750 | 1.0 s | 1.9 s |
*У 1 ранга полный cap 900 (12 HP лечения) и 2 ранга 1200 (16 HP); +19 HP невозможны из одного полного запаса без подпитки. Время — математическая цель при достаточном ресурсе, без внешних healing/урона/отмен.
5 сердец = 10 HP = 750 blood = 2.5 капли независимо от ранга; 3 подтверждённых броска и питьё одной капли обеспечивают 2 сердца. На L10 12 капель at full = 3600 blood; восстановление из 1 до 20 HP = 4.75 капли, два таких отхода расходуют 9.5 капли, остаётся 2.5 до голода/ауры/прочих затрат. Бой против серебра: высокое sustain не полная invulnerability, burst до смерти остаётся опасным. 
Нативная 5-сердец/s скорость существует на всех рангах: ступени 1–9 в новой схеме намеренно медленнее, поэтому нужна проверка раннего игрового опыта; не выдавать это за buff всем рангам. Если результаты неблагоприятны на конкретном ранге — тюнинг с владельцем или отключить feature flag для safe native fallback.

### Scheduler внутри Witchery
В новой схеме AUTO по умолчанию, no key to begin every heal, no heal cap by combat. На каждом server tick evaluate alive actual vampire, level/cap, deficit, blood>=75, optional manual pause (сохранение крови из ранней концепции, не окончательный UI/default binding; OFF не вызывает параллельный native auto heal, отдельный runtime feature-off/rollback возвращает native). При непрерывной eligibility: первое событие через interval ticks, затем раз в interval. При full HP или blood<75, cure/death/logout reset timer; no banking or catch-up pulse. On rank change reset/recompute bounded cadence. Partial HP deficit: default keep native fixed 75 per heal(1 HP) attempt if not canceled; benchmark fractional final heal, don't change rounding/economy without approval. Preserve native event publishing/cancel order, BloodPoolHandler, heal(), hunger, NeoVitae and maxHealth; if BloodHealing event canceled, don't consume blood or retry extra; subsequent interval normal. Observe actual health delta for HUD; do not infer successful heal from an event that can be canceled.
Prefer verified public hook if it controls cadence before random boolean. Cancellable BloodHealing occurs *after* random chance, so merely allowing each Nth native event cannot guarantee deterministic ticks; independently scheduling another heal is forbidden. If no public cadence hook, use narrow version/hash-pinned compatibility instrumentation at eligibility/random scheduling condition (exact bytecode verified during spike; no whole handleBloodHealing replacement, no guessed signatures); preserve rest of original method. Avoid consuming scheduler on full HP even if random check occurs before hp check. Feature flag disabled restores native behavior; if hook mismatches, fail safe to native/disable feature with clear diagnostic; no double healing. No new blood pool, XP, maxHP, aura-driven healing. 
### A/B candidates
A ORIGINAL control: native untouched. B equal deterministic 2t at all ranks control (isolates randomness). C target ranked schedule above. Compare A/B/C on isolated full THEUGRY profile; preserve native if compatibility fails or evidence says poor, revise numbers/rollback feature with owner. Optional manual pause is separate UI/intent feature, not prerequisite for passive. 
## Runtime A/B/C обязательный перед одобрением релиза
Использовать изолированный тестовый dedicated server с тем же lock/config и клиентами, не production. Зафиксировать snapshot, JAR hashes, player ranks/HP cap, debug blood, tick/TPS, food/saturation. Один и тот же мир/seed, темное безопасное место, без regen potions/absorption, не допускать sun/garlic/доп расход на голод, bloodstone pendant/NeoVitae off в контроле. Отдельные серии с совместимыми предметами/модами ON. 
1. A native без addon gameplay; debug observer только читает тики/health/blood, не меняет события; безопасно выставить состояние в isolated controlled scenario через проверенный API/команду, не выдумывать команды.
2. L1, 3, 7, 10 (повторить все 1–10) при blood 0, 74, 75, 300, полная ёмкость; отдельно ровно -4, -10 и при достаточном ресурсе -19 HP. Если rank HP cap иной, использовать контролируемые deficit, не фиксировать общий max. 30+ повторов для каждой ключевой ячейки, записать таблицу actual health delta, blood delta, food, timestamp server tick, wall time и отмену; не смешивать траты hunger с healing.
3. Записать действительный in-game HUD видео для L3/7/10, начало с низким HP, 1 капля крови, далее полным резервом; вывести график health и blood по времени, summary P50/P95, TPS/MSPT, число cancelled events и завершение. Видео показывает штатные сердца/кровь, не реконструкцию. Снять duel (равный DPS преследователь, серия попаданий, пауза, питьё из трости, повтор) отдельно; HPS, time-to-kill или время до 1HP, blood endurance, реальные затраты.
4. TPS 20 и искусственно сниженный стабильный TPS (в тесте), maxHP, fractional HP deficit, dead/cured, rejoin, starvation, normal/silver/fire damage, healing cancellation, regen potion, armor, bloodstone/NeoVitae, multiplayer. Проверить что source observer не генерирует лишний heal и no blood spend when maxHP attributable to healing. 
5. B and C stage after authorized implementation spike: exact same scenarios; measure 8/4/3/2 tick cadence, 1 active path, default AUTO, maxHP/blood<75 resets, no backlog, rank transitions, disconnect/rejoin, 0/1/partial health deficit, cancellation at upcoming pulse, TPS 20/10, death/cure, manual pause only if included, off->resume no burst, feature rollback native. Compare median/P95, blood/actual HP, CPU/network, compatibility. Disable feature returns native.
6. Acceptance: C matches target cadence within server tick precision when eligible, 1 HP/75 per original non-cancelled heal, no double healing, no cost on full HP / canceled BloodHealing, same event flow, measured PvP/PvE balance and acceptable low-rank progression. Capture in-game video + CSV evidence, run A/B/C including actual silver + Fire Aspect hit and retreat 1–3 s with blood measurement. Owner approves or tunes after tests, native fallback if incompatibility. No runtime = BLOCKED, don't fabricate gameplay results.
