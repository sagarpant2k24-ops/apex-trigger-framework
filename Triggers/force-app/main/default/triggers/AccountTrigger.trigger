trigger AccountTrigger on Account (before delete, after update) {
    new AccountTriggerHandler().run();
}