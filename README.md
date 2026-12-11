## Описание проекта

Демонстрационный проект интеграции IP-АТС **Asterisk (PJSIP)** с базой данных **PostgreSQL** через драйвер **ODBC** (архитектура Asterisk Realtime - ARA).

### Что реализовано
* **Интеграция с БД:** Asterisk берет данные для регистрации SIP-клиентов (`endpoints`, `auths`, `aors`) напрямую из БД.
* **Инкапсуляция данных в БД с помощью VIEW:** Вместо прямого изменения системных таблиц Asterisk используются SQL-представления (`ps_*`), которые на лету преобразуют данные из общей таблицы сотрудников `employees` (которая может использоваться не только для телефонии).
* **Маршрутизация:** Настроен базовый диалплан для внутренних звонков между трехзначными номерами (тестовые номера: `101`, `102`, `103`).
* **Логирование звонков (CDR):** История всех вызовов автоматически выгружается из Asterisk в таблицу `cdr` базы данных через `cdr_adaptive_odbc`.

## Структура проекта

### Структура проекта для демонстрации

```text
/ (корень)
├── README.md                            # Описание приложения
├── etc/                                 # Системные конфиги Linux (/etc/)
│   ├── odbc.ini                         # Настройка драйвера PostgreSQL Unicode (/etc/odbc.ini)
│   └── asterisk/                        # Конфигурационные файлы АТС (/etc/asterisk/)
│       ├── cdr_adaptive_odbc.conf       # Выгрузка истории звонков (CDR) в PostgreSQL
│       ├── extconfig.conf               # Маппинг сущностей PJSIP на таблицы/VIEW в БД (ARA)
│       ├── extensions.conf              # Диалплан (маршрутизация внутренних вызовов)
│       ├── modules.conf                 # Порядок загрузки модулей (preload ODBC до PJSIP)
│       ├── pjsip.conf                   # Настройка сетевого транспорта (UDP 5060)
│       ├── res_odbc.conf                # Подключение Asterisk к системному ODBC
│       └── sorcery.conf                 # Переключение PJSIP на чтение из Realtime
└── sql/                                 # Скрипты базы данных PostgreSQL
    ├── 01_schema_and_views.sql          # Таблица employees, слой адаптации VIEW (ps_*) и таблица cdr
    └── 02_test_data.sql                 # Тестовые сотрудники (101, 102, 103)
```

### Реальная структура файлов на Linux сервере

```text
/ (корень файловой системы Ubuntu Server)
│
├── etc/                                      # Системные конфигурации
│   ├── odbc.ini                              # Настройки подключения unixODBC к PostgreSQL
│   └── asterisk/                             # Рабочая директория конфигов Asterisk
│       ├── modules.conf                      # Порядок загрузки модулей (preload ODBC)
│       ├── res_odbc.conf                     # Авторизация Asterisk в ODBC
│       ├── extconfig.conf                    # Связь сущностей ARA с таблицами/VIEW в БД
│       ├── sorcery.conf                      # Переключение PJSIP на Realtime
│       ├── pjsip.conf                        # Настройка UDP-транспорта (порт 5060)
│       ├── extensions.conf                   # Диалплан маршрутизации звонков
│       └── cdr_adaptive_odbc.conf            # Настройка записи истории звонков в БД
│
└── usr/lib/x86_64-linux-gnu/asterisk/modules/ # Скомпилированные модули Asterisk
    ├── res_odbc.so                           # Модуль работы с ODBC
    ├── res_config_odbc.so                    # Драйвер Asterisk Realtime Architecture (ARA)
    └── cdr_adaptive_odbc.so                  # Модуль записи CDR в БД
```