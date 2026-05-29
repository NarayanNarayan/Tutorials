/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
#include <iostream>
#include <string>
struct NotificationPipeline{
    virtual ~NotificationPipeline()=default;
    void send(const std::string& user, const std::string& text){ prepare(user); deliver(text); audit(user); }
    virtual void deliver(const std::string& text)=0;
    void prepare(const std::string& user){ std::cout<<"Prepare payload for "<<user<<"\n"; }
    void audit(const std::string& user){ std::cout<<"Audit log for "<<user<<"\n"; }
};
struct EmailPipeline: NotificationPipeline{ void deliver(const std::string& text) override { std::cout<<"Email => "<<text<<"\n"; } };
struct SmsPipeline: NotificationPipeline{ void deliver(const std::string& text) override { std::cout<<"SMS => "<<text<<"\n"; } };
int main(){ std::cout<<"=== Template Method Demo ===\n"; EmailPipeline{}.send("alice","Order delivered"); SmsPipeline{}.send("bob","Order delayed"); std::cout<<"=== Done ===\n"; }
