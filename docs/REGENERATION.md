# Проверка регенерации Witchery 0.5.43 — code audit + v0.4 target + A/B protocol
**Дата:** 23.12.2026. Статус: архитектура регенерации одобрена владельцем; JAR повторно проверен, расчёт распределения выполнен; **runtime MC-клиент/сервер не запущен, игрового замера нет**. Это не бенчмарк in-game; числа-кандидаты требуют A/B и баланс-тестов.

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

## Целевой дизайн v0.4 — экономика крови и темп
Владелец уточнил: 12 капель должны обеспечивать 5 полных стандартных восстановлений здоровья, а скорость относительно v0.3 немного снизить. Native 1 капля=300, L10=3600. Стандартная шкала 20 HP: 5×20=100 HP, поэтому расход 3600/100=36 blood/HP (было 75, −52%). 72 blood/сердце, 360 (1.2 капли) за 5 сердец, 720 (2.4 капли) за 20 HP. 19 HP от 1→20 стоит 684=2.28 капли, пять таких восстановлений стоят 3420 (остаток 180). Из изолированных 300 blood — 8 полноценных импульсов (4 сердца), 12 остаток; совокупный потенциал 4.1667 сердца/каплю. Новая throw proposal: mob +150, player +300 на подтверждённый hit; две моб-цели или одна player дают 300 (вместо прежних 3 попаданий), 150 =4 целых HP +6 остатка, 300 =8 HP +12; это усиливает доход при 36/HP, тщательно проверить фарм/cooldown/питьё. Не гарантировать 5 шкал с нестандартным maxHealth, голодом, аурой или другими тратами. MaxHealth и cap прежние. L1 cap 900 =25 HP; L3 cap 1500 =41 полных HP +24 blood; L7 cap 2400 =66 HP +24; L10 cap 3600 =100 HP. Endurance выросла у всех рангов, проверить дуэли и PvE.
 
Предлагаемый L10: 4 сердца/s вместо 5 (−20%), 1 HP через чередующиеся интервалы 3/2 ticks (2 HP/5t), deterministic cadence, минимальная дискретность 1 tick. При 20 TPS:
| Rank | interval | HP/s | сердца/s | Blood/s | +10 HP | +19 HP |
|---|---|---:|---:|---:|---:|---:|
| 1–2 | 8t | 2.5 | 1.25 | 90 | 4s | 7.6s |
| 3–6 | 4t | 5 | 2.5 | 180 | 2s | 3.8s |
| 7–9 | 3t | 6.67 | 3.33 | 240 | 1.5s | 2.85s |
| 10 | 3/2t | 8 | 4 | 288 | 1.25s | 2.4s |
L10 20 HP in 50t =2.5s; 19 HP, first 3t then 2t, 48t=2.4s. Model assuming continuous eligibility, no other damage, cancellation or costs. Lower ranks retain v0.3 proposed speed; 36 same cost globally within addon healing, not all blood usages. 10 TPS doubles wall time, no catch-up. 

### Transaction and scheduler
AUTO passive when living vampire, deficit>0, blood>=36, not approved pause; zero healing spend when full, stop when <36. Each eligible pulse 1 HP, 36 fixed per noncancelled original heal attempt; fractional final deficit retains fixed native-style cost provisionally, benchmark fractional/rounding separately. First event after interval; L10 phase 3t then 2t repeat; reset cadence/phase on eligibility loss, cure/death/logout/rank change; no backlog. Optional manual conservation pause remains separate, not mandatory. Canceled BloodHealing = no cost/extra retry. Preserve native BloodHealing event, BloodPoolHandler, heal(), sequence hunger/NeoVitae, maxHP and capacity. 
Change threshold AND debit in healing-specific native path atomically, never global BloodPoolHandler or literal 75 across Witchery (sun threshold 75 and other costs unaffected). Public verified cadence/cost hook if available; else narrow version/hash-pinned compatibility adapter at exact eligibility/random gate and heal-only debit; no independent healing scheduler, no replacement of whole method. BloodHealing event alone is emitted after RNG, cannot guarantee deterministic timings. If any required hook unavailable, safely fall back to native eligibility75/debit75/RNG together; no half-applied cost. Observe actual heal delta for HUD, no false pulse. 
A native 75/RNG; B uniform 2t/75 variance control; C v0.3 ranked 8/4/3/2t and 75 historical comparison; D new 8/4/3/(3/2)t at 36. Test isolated full pack, optionally separate rate-only and cost-only comparisons. No runtime evidence yet; not measured or approved for release.

## Runtime A/B/C/D обязательный перед релизом
Использовать изолированный тестовый dedicated server с тем же lock/config и клиентами, не production. Зафиксировать snapshot, JAR hashes, player ranks/HP cap, debug blood, tick/TPS, food/saturation. Один и тот же мир/seed, темное безопасное место, без regen potions/absorption, не допускать sun/garlic/доп расход на голод, bloodstone pendant/NeoVitae off в контроле. Отдельные серии с совместимыми предметами/модами ON. 
1. A native без addon gameplay; debug observer только читает тики/health/blood, не меняет события; безопасно выставить состояние в isolated controlled scenario через проверенный API/команду, не выдумывать команды.
2. Ranks 1–10, blood 0/35/36/74/75/300/684/720/full, deficit 0/fractional/1/4/10/19; 30+ key repeats, record actual health/blood/event/tick/food. At L10 safely induce ten separate 10 HP deficits (100 HP cumulative) in controlled staging, no unrelated blood spend -> exactly 3600 consumed. 300 yields 8 HP +12 remaining. Do not set HP zero.
3. Записать действительный in-game HUD видео для L3/7/10, начало с низким HP, 1 капля крови, далее полным резервом; вывести график health и blood по времени, summary P50/P95, TPS/MSPT, число cancelled events и завершение. Видео показывает штатные сердца/кровь, не реконструкцию. Снять duel (равный DPS преследователь, серия попаданий, пауза, питьё из трости, повтор) отдельно; HPS, time-to-kill или время до 1HP, blood endurance, реальные затраты.
4. TPS 20 и искусственно сниженный стабильный TPS (в тесте), maxHP, fractional HP deficit, dead/cured, rejoin, starvation, normal/silver/fire damage, healing cancellation, regen potion, armor, bloodstone/NeoVitae, multiplayer. Проверить что source observer не генерирует лишний heal и no blood spend when maxHP attributable to healing. 
5. B/C/D compare cadence and cost vs native; D 8/4/3/3+2t, L10 two pulses/5t, 36 per full HP, threshold36 and debit36, native compatibility fallback restores both 75 and RNG. Test full/low blood reset, level transitions, logout, canceled event, death/cure, fractional deficit, TPS20/10, pressure, partial cost, low-rank endurance, cadence & bloodstone/NeoVitae. Verify non-heal sunlight threshold75 and hunger costs unchanged.
6. Acceptance D: 100 HP for 3600 in controlled isolated full deficits; L10 4 hearts/s/288 blood/s; no charge at full HP or canceled native event, 1 native transaction, no dual healing, no changed sun/hunger. A/B/C/D actual duel evidence (silver ×2 and Fire Aspect ×3, retreat 1/2/3 s, net HP and blood economy), lower ranks/cane/NeoVitae/farming and safeguards. Tune after user review; no live runtime => BLOCKED, don't fabricate data.
