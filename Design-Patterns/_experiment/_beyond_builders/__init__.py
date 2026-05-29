"""Beyond-GoF pattern builder registry."""

from __future__ import annotations

import importlib

_04_enterprise = importlib.import_module(".04_enterprise", __package__)
_05_architecture = importlib.import_module(".05_architecture", __package__)
_06_concurrency = importlib.import_module(".06_concurrency", __package__)
_07_integration = importlib.import_module(".07_integration", __package__)
_08_frontend = importlib.import_module(".08_frontend", __package__)
_09_grasp = importlib.import_module(".09_grasp", __package__)
_10_security = importlib.import_module(".10_security", __package__)
_11_posa = importlib.import_module(".11_posa", __package__)

BUILDERS: dict[str, callable] = {
    "Repository": _04_enterprise.repository,
    "UnitOfWork": _04_enterprise.unit_of_work,
    "DataMapper": _04_enterprise.data_mapper,
    "ActiveRecord": _04_enterprise.active_record,
    "ServiceLayer": _04_enterprise.service_layer,
    "TableDataGateway": _04_enterprise.table_data_gateway,
    "IdentityMap": _04_enterprise.identity_map,
    "LazyLoad": _04_enterprise.lazy_load,
    "DomainModel": _04_enterprise.domain_model,
    "TransactionScript": _04_enterprise.transaction_script,
    "MVC": _05_architecture.mvc,
    "MVP": _05_architecture.mvp,
    "MVVM": _05_architecture.mvvm,
    "LayeredArchitecture": _05_architecture.layered_architecture,
    "Hexagonal": _05_architecture.hexagonal,
    "CleanArchitecture": _05_architecture.clean_architecture,
    "Microservices": _05_architecture.microservices,
    "EventDriven": _05_architecture.event_driven,
    "CQRS": _05_architecture.cqrs,
    "EventSourcing": _05_architecture.event_sourcing,
    "Saga": _05_architecture.saga,
    "ApiGateway": _05_architecture.api_gateway,
    "BFF": _05_architecture.bff,
    "CircuitBreaker": _05_architecture.circuit_breaker,
    "Bulkhead": _05_architecture.bulkhead,
    "ProducerConsumer": _06_concurrency.producer_consumer,
    "ThreadPool": _06_concurrency.thread_pool,
    "ReadWriteLock": _06_concurrency.read_write_lock,
    "FuturePromise": _06_concurrency.future_promise,
    "ActorModel": _06_concurrency.actor_model,
    "MapReduce": _06_concurrency.map_reduce,
    "GuardedSuspension": _06_concurrency.guarded_suspension,
    "ObjectPool": _06_concurrency.object_pool,
    "AntiCorruptionLayer": _07_integration.anti_corruption_layer,
    "StranglerFig": _07_integration.strangler_fig,
    "Outbox": _07_integration.outbox,
    "IdempotentConsumer": _07_integration.idempotent_consumer,
    "RetryWithBackoff": _07_integration.retry_with_backoff,
    "DatabasePerService": _07_integration.database_per_service,
    "FluxRedux": _08_frontend.flux_redux,
    "ContainerPresentational": _08_frontend.container_presentational,
    "OptimisticUI": _08_frontend.optimistic_ui,
    "InfiniteScroll": _08_frontend.infinite_scroll,
    "RealtimePush": _08_frontend.realtime_push,
    "GRASP": _09_grasp.grasp,
    "DependencyInjection": _09_grasp.dependency_injection,
    "InversionOfControl": _09_grasp.inversion_of_control,
    "NullObject": _09_grasp.null_object,
    "Specification": _09_grasp.specification,
    "SecureProxy": _10_security.secure_proxy,
    "ClaimsBasedIdentity": _10_security.claims_based_identity,
    "SecretsVault": _10_security.secrets_vault,
    "Reactor": _11_posa.reactor,
    "Proactor": _11_posa.proactor,
    "ActiveObject": _11_posa.active_object,
    "Broker": _11_posa.broker,
    "LeaderFollowers": _11_posa.leader_followers,
    "HalfSyncHalfAsync": _11_posa.half_sync_half_async,
}

__all__ = ["BUILDERS"]
