/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
#include <iostream>
#include <memory>
#include <string>
struct Handler {
    std::shared_ptr<Handler> next;
    std::shared_ptr<Handler> setNext(std::shared_ptr<Handler> n){ next=n; return n; }
    void handle(int p, const std::string& m){ if (!process(p,m) && next) next->handle(p,m); }
    virtual bool process(int p, const std::string& m)=0; virtual ~Handler()=default;
};
struct EmailHandler: Handler{ bool process(int p,const std::string& m) override { if (p<=1){ std::cout<<"Email: "<<m<<"\n"; return true; } return false; } };
struct SmsHandler: Handler{ bool process(int p,const std::string& m) override { if (p==2){ std::cout<<"SMS: "<<m<<"\n"; return true; } return false; } };
struct PagerHandler: Handler{ bool process(int,const std::string& m) override { std::cout<<"Pager: "<<m<<"\n"; return true; } };
int main(){ std::cout<<"=== Chain Demo ===\n"; auto root=std::make_shared<EmailHandler>(); root->setNext(std::make_shared<SmsHandler>())->setNext(std::make_shared<PagerHandler>()); root->handle(1,"Order shipped"); root->handle(2,"Payment delayed"); root->handle(3,"Warehouse outage"); std::cout<<"=== Done ===\n"; }
