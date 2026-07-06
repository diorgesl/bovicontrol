#!/bin/bash
# Create DDD directory structure for all bounded contexts
cd /Users/diorgera/Projetos/bovicontrol/backend

for domain in Identity Administration Livestock Financial Commercial Analytics AI Assets Notification Integration; do
    for layer in Domain/Entities Domain/ValueObjects Domain/Services Domain/Events Domain/Repositories/Interfaces \
                  Application/UseCases Application/DTOs Application/Commands Application/Queries Application/Interfaces \
                  Infrastructure/Repositories Infrastructure/Services Infrastructure/EventHandlers \
                  Presentation/Controllers Presentation/Requests Presentation/Resources; do
        mkdir -p "app/Domains/$domain/$layer"
    done
done

mkdir -p app/Shared/Domain/{Entities,ValueObjects,Services}
mkdir -p app/Shared/Infrastructure/{Middleware,EventBus,Persistence}
mkdir -p app/Shared/Presentation

echo "DDD structure created successfully"
