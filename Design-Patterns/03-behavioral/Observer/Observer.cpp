/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct Subscriber{ virtual ~Subscriber()=default; virtual void update(const std::string& event)=0; };
struct EmailSubscriber: Subscriber{ void update(const std::string& event) override { std::cout<<"Email => "<<event<<"\n"; } };
struct SmsSubscriber: Subscriber{ void update(const std::string& event) override { std::cout<<"SMS => "<<event<<"\n"; } };
struct OrderEvents{ std::vector<std::shared_ptr<Subscriber>> subs; void subscribe(std::shared_ptr<Subscriber> s){ subs.push_back(std::move(s)); } void publish(const std::string& event){ for (auto& s: subs) s->update(event); } };
int main(){ std::cout<<"=== Observer Demo ===\n"; OrderEvents e; e.subscribe(std::make_shared<EmailSubscriber>()); e.subscribe(std::make_shared<SmsSubscriber>()); e.publish("Order A-200 shipped"); std::cout<<"=== Done ===\n"; }
