// all a,b,c>0, a<=b<c, |a^3+b^3-c^3|<=NMAX, c in [lo,hi], c%m==r
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#define NMAX 2500
int main(int argc,char**argv){
  int64_t lo=atoll(argv[1]),hi=atoll(argv[2]),m=atoll(argv[3]),r=atoll(argv[4]);
  for(int64_t c=lo;c<=hi;c++){ if(c%m!=r)continue;
    int64_t c3=c*c*c,a=1,b=c-1,a3=1,b3=b*b*b;
    while(a<=b){
      int64_t s=a3+b3-c3;
      if(s>NMAX){b--;b3=b*b*b;}
      else { if(s>=-NMAX && s!=0) printf("%lld %lld %lld %lld\n",(long long)s,(long long)a,(long long)b,(long long)c);
             a++;a3=a*a*a; }
    }
  }
  return 0;
}
