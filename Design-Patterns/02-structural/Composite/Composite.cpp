/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct Widget{ virtual ~Widget()=default; virtual void render(int depth) const=0; };
struct Button: Widget{ std::string name; explicit Button(std::string n):name(std::move(n)){} void render(int d) const override{ std::cout<<std::string(d*2,' ')<<"- Button:"<<name<<"\n"; } };
struct Panel: Widget{
    std::string name; std::vector<std::shared_ptr<Widget>> children; explicit Panel(std::string n):name(std::move(n)){}
    void add(std::shared_ptr<Widget> w){ children.push_back(std::move(w)); }
    void render(int d) const override{ std::cout<<std::string(d*2,' ')<<"+ Panel:"<<name<<"\n"; for (auto& c: children) c->render(d+1); }
};
int main(){ std::cout<<"=== Composite Demo ===\n"; auto root=std::make_shared<Panel>("Dashboard"); root->add(std::make_shared<Button>("Refresh")); auto tb=std::make_shared<Panel>("Toolbar"); tb->add(std::make_shared<Button>("Save")); tb->add(std::make_shared<Button>("Export")); root->add(tb); root->render(0); std::cout<<"=== Done ===\n"; }
