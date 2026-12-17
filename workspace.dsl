
workspace "Change Management" "Інформаційна система керування змінами в ІТ-інфраструктурі та сервісах" {

    !impliedRelationships false

    model {

        initiator = person "Ініціатор зміни" "Працівник, який потребує внесення зміни в ІТ-інфраструктуру або сервіс"

        manager = person "Менеджер змін" "Працівник, відповідальний за координацію процесу керування змінами"

        approver = person "Погоджувач змін" "Працівник, відповідальний за прийняття рішення щодо зміни"

        specialist = person "ІТ-спеціаліст" "Відповідальний за реалізацію змін в ІТ-інфраструктурі"

        tester = person "Тестувальник" "Відповідальний за перевірку якості та результатів реалізації змін"

        admin = person "Адміністратор" "Працівник, відповідальний за адміністрування інформаційної системи"

        system = softwareSystem "ІС керування змінами в ІТ-інфраструктурі та сервісах" "Забезпечує керування життєвим циклом змін в ІТ-інфраструктурі та сервісах" {

        web = container "Вебзастосунок" "Забезпечує інтерфейс взаємодії користувачів з інформаційною системою" "React, TypeScript" {
            tags "Web"
        }

        api = container "Backend" "Реалізує бізнес-логіку керування змінами, планування, погодження, перевірки конфліктів та контролю доступу" "Python, FastAPI" {

            // Шар представлення

            group "Шар представлення" {

                authFilter = component "Фільтр автентифікації та авторизації" "Перевіряє автентифікацію користувачів та відповідні права. UC-01, UC-18" "FastAPI Dependency"

                requestController = component "Контролер запитів на зміни" "Приймає запити на зміну та їх редагування. UC-02, UC-03, UC-04, UC-05" "FastAPI Router"

                approvalController = component "Контролер погоджень" "Приймає рішення щодо погодження або відхилення запиту на зміни. UC-06" "FastAPI Router"

                planningController = component "Контролер планування часу" "Приймає запити на перевірку часових конфліктів та коригує час. UC-08, UC-10" "FastAPI Router"

                componentController = component "Контролер перевірки ІТ-компонентів" "Приймає запити на перевірку перетинів ІТ-компонентів. UC-09" "FastAPI Router"
                   
                planController = component "Контролер планів" "Приймає дані планів реалізації, rollback-планів. UC-11" "FastAPI Router"
                
                resultController = component "Контролер результатів" "Приймає дані результатів реалізації та тестування. UC-12, UC-13, UC-14, UC-15, UC-16, UC-17" "FastAPI Router"

                accessController = component "Контролер прав доступу" "Приймає запити на вхід до системи та адміністрування прав доступу. UC-01, UC-18" "FastAPI Router"

            }

            // Шар застосунку та домену

            group "Шар застосунку та домену" {

                requestService = component "Керування запитами на зміни" "Керує запитами та підбором workflow.\n UC-02, UC-03, UC-04, UC-05" "Python"

                approvalService = component "Керування погодженнями" "бробляє рішення, оновлює статуси та ініціює сповіщення.\n UC-06, UC-07" "Python"

                timeService = component "Керування часовими перетинами" "Перевіряє часові конфлікти та координує перепланування. \n UC-08, UC-10" "Python"

                componentService = component "Керування перетинами ІТ-компонентів" "Виявляє спільні ІТ-компоненти та перевіряє їх сумісність.\n UC-09" "Python"

                planService = component "Керування планами" "Забезпечує погодження планy реалізації та rollback-планy. UC-11" "Python"

                resultService = component "Керування результатами змін" "Фіксує результати реалізації, тестування та веде історію змін.\n UC-12, UC-13, UC-14, UC-15, UC-16, UC-17" "Python"

                accessService = component "Керування доступом" "Керує користувачами, ролями та правами доступу. UC-01, UC-18" "Python"

            }

            // Інфраструктурний шар

            group "Інфраструктурний шар" {

                Repository = component "Репозиторій MySQL" "Реалізують РепозиторійЗапитів, РепозиторійЗмін, РепозиторійКористувачів та Прав" "Python, SQL"{
                    tags "Repository"
                }

                calendarAdapter = component "Адаптер календаря" "Реалізує інтерфейс СервісКалендаря." "Python, Google Calendar API"

                queueAdapter = component "Адаптер сповіщень" "Публікує повідомлення в чергу." "Python"

            }

        }

        db = container "База даних"  "Зберігає дані користувачів, проєктів, запитів та змін" "MySQL" {
            tags "Database"
        }

            queue = container "Брокер повідомлень" "Зберігає повідомлення в черзі до моменту їх обробки" "RabbitMQ" {
                tags "Queue"
            }

            worker = container "Обробник сповіщень" "Отримує повідомлення з черги, формує електронні листи та надсилає їх через Gmail API" "Python"

        }

        calendar = softwareSystem "Google Calendar" "Зберігає інформацію про розклад запланованих змін" {
            tags "External"
        }

        gmail = softwareSystem "Gmail" "Забезпечує доставку електронних листів" {
            tags "External"
        }

        // ======================================
        // Зв'язки C1
        // ======================================

        initiator -> system "Створює запит на зміну"
        manager -> system "Координує процес планування зміни"
        approver -> system "Погоджує або відхиляє запити"
        specialist -> system "Аналізує перетини ІТ-компонентів та фіксує результати реалізації змін"
        tester -> system "Перевіряє результати виконання зміни"
        admin -> system "Налаштовує права доступу користувачів"

        system -> calendar "Резервує час реалізації зміни"

        system -> gmail "Надсилає листи"

        // ======================================
        // Зв'язки C2
        // ======================================

        initiator -> web "Створює запити на зміну" "HTTPS"
        manager -> web "Координує процес планування змін" "HTTPS"
        approver -> web "Погоджує або відхиляє запити" "HTTPS"
        specialist -> web "Аналізує конфлікти та фіксує результати реалізації" "HTTPS"
        tester -> web "Фіксує результати тестування" "HTTPS"
        admin -> web "Керує користувачами, ролями та правами доступу" "HTTPS"

        web -> api "Надсилає запити та отримує результати їх обробки" "REST API, JSON, HTTPS"

        api -> db "Зчитує та зберігає дані" "MySQL Protocol (TCP/IP), TLS"

        api -> calendar "Реєструє нові події в календарі" "Google Calendar API, HTTPS, OAuth 2.0"

        api -> queue "Публікує події для сповіщень" "AMQP" {
            tags "Async"
        }

        worker -> queue "Отримує повідомлення з черги" "AMQP" {
            tags "Async"
        }

        worker -> gmail "Надсилає електронні листи" "Gmail API, HTTPS, OAuth 2.0"

        // ======================================
        // Зв'язки C3
        // ======================================

        // Взаємодія вебзастосунку з Backend

        web -> authFilter "Надсилає захищені запити" "REST API, JSON, HTTPS"

        web -> accessController "Передає облікові дані для входу" "REST API, JSON, HTTPS"

        // Фільтр автентифікації та авторизації

        authFilter -> requestController "Дозволяє керування запитами на зміни"

        authFilter -> approvalController "Дозволяє погодження або відхилення змін"

        authFilter -> planningController "Дозволяє планування змін"

        authFilter -> componentController "Дозволяє перевірку ІТ-компонентів"

        authFilter -> resultController "Дозволяє керування результатами змін"

        authFilter -> accessController "Дозволяє адміністративні операції"

        authFilter -> planController "Дозволяє керування планами"


        // Контролери та компоненти бізнес-логіки
        
        requestController -> requestService "Викликає операції керування запитами"

        approvalController -> approvalService "Передає рішення щодо зміни"

        planningController -> timeService "Ініціює перевірку часових конфліктів та перепланування"

        componentController -> componentService "Ініціює перевірку сумісності ІТ-компонентів"

        resultController -> resultService "Передає результати виконання змін"

        accessController -> accessService "Передає запити на керування доступом"

        planController -> planService "Передає дані планів реалізації та rollback-планів"


        // Керування запитами на зміни

        requestService -> Repository "Створює та оновлює запити"


        // Керування погодженнями

        approvalService -> Repository "Отримує запити, зберігає рішення та оновлює статуси змін"

        approvalService -> queueAdapter "Ініціює сповіщення про прийняте рішення"


        // Керування часовими перетинами

        timeService -> Repository "Отримує заплановані зміни, оновлює час та зберігає рішення"

        timeService -> componentService "Ініціює перевірку сумісності при часовому перетині"

        timeService -> calendarAdapter "Резервує час"


        // Керування перетинами ІТ-компонентів

        componentService -> Repository "Отримує дані ІТ-компонентів"


        // Керування планами

        planService -> Repository "Отримує та зберігає плани реалізації й rollback-плани"


        // Керування результатами змін

        resultService -> Repository "Зберігає результати реалізації й тестування та отримує історію змін"


        // Керування користувачами та доступом

        accessService -> Repository "Отримує та оновлює дані користувачів, ролей і прав доступу"


        // Доступ до бази даних

        Repository -> db "Зчитує та зберігає дані" "MySQL Protocol (TCP/IP), TLS"


        // Взаємодія із зовнішнім календарем

        calendarAdapter -> calendar "Реєструє події в календарі" "Google Calendar API, HTTPS, OAuth 2.0"


        // Взаємодія з брокером повідомлень

        queueAdapter -> queue "Надсилання сповіщень до черги" "AMQP" {
            tags "Async"
        }

        // ======================================
        // Середовище розгортання Production
        // ======================================

        prod = deploymentEnvironment "Production" {

            deploymentNode "Пристрій користувача" "" "ПК або смартфон, веббраузер" {

                webInst = containerInstance web

            }

            deploymentNode "Хмарне середовище Production" {

                deploymentNode "Хмарна платформа" "" "PaaS" {

                    hosting = infrastructureNode "Статичний хостинг" "Роздача статичних файлів React SPA" "Static Hosting"

                    //gateway = infrastructureNode "HTTPS-шлюз" "TLS, маршрутизація API-запитів" "Managed Reverse Proxy"

                    deploymentNode "Web Service" "" "Python Runtime" {

                        apiInst = containerInstance api

                    }

                    deploymentNode "Background Worker" "" "Python Runtime" {

                        workerInst = containerInstance worker

                    }
                }

                deploymentNode "Керований брокер повідомлень" "" "Managed Message Broker" {

                    queueInst = containerInstance queue

                }

                deploymentNode "Керована база даних" "" "DBaaS" {

                    dbInst = containerInstance db

                }
            }

            // Завантаження вебзастосунку

            webInst -> hosting "Завантажує SPA" "HTTPS"

            // Взаємодія з Backend

            //webInst -> gateway "Надсилає API-запити" "HTTPS, JSON"

            //gateway -> apiInst "Передає запити до Backend" "HTTP"

        }

    }

    views {

        systemContext system "C1" "Діаграма системного контексту" {
            include *
        }

        container system "C2" "Діаграма контейнерів" {
            include *
        }

        component api "C3" "Діаграма компонентів Backend" {
            include *
        }


        dynamic system "UC08" "Перевірити конфлікти в календарі" {
            
            manager -> web "Ініціює перевірку конфліктів у календарі"

            web -> api "Надсилає запит на перевірку часових перетинів"

            api -> db "Отримує дані запиту на зміну"

            api -> db "Отримує дані запланованих змін за часовим інтервалом"

            //web -> manager "Запит на затвердження часу виконання зміни"

            manager -> web "Затверджує запланований час виконання зміни"

            web -> api "Передає підтвердження затвердження часу"

            api -> calendar "Реєструє погоджену зміну в календарі"

            api -> db "Зберігає зміну та прийняте рішення"
        }

        deployment system prod "Deployment" "Діаграма розгортання — середовище Production" {

            include *

            //exclude relationship==webInst->apiInst

        }

        styles {

            element "Person" {
                shape Person
                background #08427B
                color #ffffff
            }

            element "Software System" {
                shape RoundedBox
                background #438DD5
                color #243D32
                width 550
                height 350
                fontSize 24
            }

            element "External" {
                background #8B8B8B
                color #40354F
                width 450
                height 250
            }

            element "Container" {
                shape RoundedBox
                background #438DD5
                color #ffffff
                width 450
                height 300
                fontSize 24
            }

            element "Component" {
                shape RoundedBox
                background #B3D3F2
                color #243D32
                width 450
                height 300
                fontSize 24
            }

            element "Web" {
                shape WebBrowser
            }

            element "Database" {
                shape Cylinder
            }

            element "Queue" {
                shape Pipe
            }

            relationship "Relationship" {
                color #808080
                style dashed
            }

            relationship "Async" {
                style dotted
            }

            element "Repository" {
                width 1800
                height 300
            }

            element "Infrastructure Node" {
                shape RoundedBox
                background #E5E5E5
                color #243D32
                width 450
                height 250
                fontSize 24
            }

        }
    }
}
