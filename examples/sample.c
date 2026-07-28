int update_value(int *value) {
    int current = *value;
    *value = current + 1;
    return *value;
}

int main(void) {
    int value = 4;
    return update_value(&value);
}

