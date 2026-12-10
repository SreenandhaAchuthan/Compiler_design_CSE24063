int main() {
    char grade = 'A';
    char message[] = "Pass";
    double score = 1.25e2;

    // The lexer should skip this comment.
    if (grade == 'A' && score > 100) {
        score--;
    }

    return 0;
}
